import {
  GetSecretValueCommand,
  SecretsManagerClient,
} from '@aws-sdk/client-secrets-manager'

const {
  DB_HOST,
  DB_PORT = '5432',
  DB_NAME,
  DB_SECRET_ARN,
  DB_CA_PATH,
} = process.env

for (const [key, value] of Object.entries({
  DB_HOST,
  DB_NAME,
  DB_SECRET_ARN,
})) {
  if (!value) {
    console.error(`Missing ${key}`)
    process.exit(1)
  }
}

const client = new SecretsManagerClient({})
const { SecretString } = await client.send(
  new GetSecretValueCommand({ SecretId: DB_SECRET_ARN }),
)
const { username, password } = JSON.parse(SecretString)

if (!username || !password) {
  console.error(`Missing username or password in secret manager`)
  process.exit(1)
}

const ssl = DB_CA_PATH
  ? `sslmode=require&sslcert=${encodeURIComponent(DB_CA_PATH)}`
  : 'sslmode=require'

process.stdout.write(
  `postgresql://${encodeURIComponent(username)}:${encodeURIComponent(password)}` +
    `@${DB_HOST}:${DB_PORT}/${DB_NAME}?${ssl}`,
)
