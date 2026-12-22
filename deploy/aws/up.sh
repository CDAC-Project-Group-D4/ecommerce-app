#!/bin/bash
set -euo pipefail
cd /opt/ecommerce

TOKEN=$(curl -fsS -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
REGION=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/region)
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)

DB_PASSWORD=$(aws ssm get-parameter --region "$REGION" --name /ecommerce/db-password --with-decryption --query Parameter.Value --output text)
JWT_SECRET=$(aws ssm get-parameter --region "$REGION" --name /ecommerce/jwt-secret --with-decryption --query Parameter.Value --output text)
GROQ_API_KEY=$(aws ssm get-parameter --region "$REGION" --name /ecommerce/groq-api-key --with-decryption --query Parameter.Value --output text || true)

umask 077
{
  printf 'DB_PASSWORD=%s\n' "$DB_PASSWORD"
  printf 'JWT_SECRET=%s\n' "$JWT_SECRET"
  printf 'GROQ_API_KEY=%s\n' "$GROQ_API_KEY"
} > .env.secrets
grep -v -E '^(DB_PASSWORD|JWT_SECRET|GROQ_API_KEY)=' .env > .env.images || true
cat .env.images .env.secrets > .env
rm -f .env.images .env.secrets

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
docker compose pull
docker compose up -d --remove-orphans
docker image prune -f
