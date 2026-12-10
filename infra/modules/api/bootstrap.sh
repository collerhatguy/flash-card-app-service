#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

# --- Packages ---
apt-get update -y
apt-get install -y nginx git curl ca-certificates
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs
npm install -g pm2

# --- Swap (small instances run out of memory during npm ci) ---
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# --- Let the GitHub Actions deploy key in ---
if [ -n "${deploy_public_key}" ]; then
  mkdir -p /home/ubuntu/.ssh
  echo "${deploy_public_key}" >> /home/ubuntu/.ssh/authorized_keys
  chown -R ubuntu:ubuntu /home/ubuntu/.ssh
  chmod 700 /home/ubuntu/.ssh
  chmod 600 /home/ubuntu/.ssh/authorized_keys
fi

# --- App folder (the pipeline fills it) ---
sudo -u ubuntu mkdir -p /home/ubuntu/flash-card-app-service

# --- Nginx reverse proxy ---
cat > /etc/nginx/sites-available/api <<'NGINX'
server {
    listen 80 default_server;
    server_name _;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX
ln -sf /etc/nginx/sites-available/api /etc/nginx/sites-enabled/api
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl restart nginx

# --- PM2 should survive reboots ---
env PATH=$PATH:/usr/bin pm2 startup systemd -u ubuntu --hp /home/ubuntu

# --- CloudWatch agent ---
wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i -E ./amazon-cloudwatch-agent.deb
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'CWAGENT'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/home/ubuntu/.pm2/logs/myapp-out.log",
            "log_group_name": "/flash-card-app/${env}/api",
            "log_stream_name": "{instance_id}-out"
          },
          {
            "file_path": "/home/ubuntu/.pm2/logs/myapp-error.log",
            "log_group_name": "/flash-card-app/${env}/api",
            "log_stream_name": "{instance_id}-error"
          }
        ]
      }
    }
  }
}
CWAGENT
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s

  # --- App config (non-secret; the password is fetched from Secrets Manager) ---
cat > /home/ubuntu/app.env <<ENV
DB_HOST=${db_host}
DB_PORT=5432
DB_NAME=${db_name}
DB_SECRET_ARN=${db_secret_arn}
AWS_REGION=${aws_region}
DB_CA_PATH=/home/ubuntu/rds-global-bundle.pem
ENV
chown ubuntu:ubuntu /home/ubuntu/app.env
chmod 600 /home/ubuntu/app.env

# --- RDS CA bundle for verified TLS ---
curl -fsSL -o /home/ubuntu/rds-global-bundle.pem https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem
chown ubuntu:ubuntu /home/ubuntu/rds-global-bundle.pem