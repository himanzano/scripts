#!/usr/bin/env bash
set -euo pipefail

# Help function
usage() {
  echo "Usage: $0 [ENV_FILE_PATH] [-h|--help]"
  echo ""
  echo "Imports secrets from a .env file into Google Cloud Secret Manager."
  echo ""
  echo "Arguments:"
  echo "  ENV_FILE_PATH Optional path to the .env file (default: .env in current directory)."
  echo ""
  echo "Options:"
  echo "  -h, --help    Show this help message and exit."
  echo ""
  echo "Requirements:"
  echo "  - The specified .env file must exist."
  echo "  - gcloud CLI installed and authenticated."
  exit 0
}

ENV_FILE=".env"

# Parse arguments
if [[ "${1:-}" == "-h" ]] || [[ "${1:-}" == "--help" ]]; then
  usage
elif [[ -n "${1:-}" ]]; then
  ENV_FILE="$1"
fi

if [[ ! -f "$ENV_FILE" ]]; then
  echo "❌ File $ENV_FILE not found"
  exit 1
fi

# Determine prefix based on filename
FILENAME=$(basename "$ENV_FILE")
PREFIX=""
if [[ "$FILENAME" == *"dev"* ]]; then
  PREFIX="dev_"
elif [[ "$FILENAME" == *"prod"* ]]; then
  PREFIX="prod_"
fi

if [[ -n "$PREFIX" ]]; then
  echo "ℹ️  Detected environment in filename: '$FILENAME'. Using prefix: '$PREFIX'"
fi

echo "🔐 Importing secrets from $ENV_FILE..."

while IFS='=' read -r KEY VALUE; do
  # Ignore empty lines or comments
  [[ -z "$KEY" || "$KEY" =~ ^# ]] && continue

  # Remove spaces
  KEY=$(echo "$KEY" | xargs)
  VALUE=$(echo "$VALUE" | sed -e 's/^["'\'']//; s/["'\'']$//')

  SECRET_NAME=$(echo "$KEY" | tr '[:upper:]' '[:lower:]')
  SECRET_NAME="${PREFIX}${SECRET_NAME}"

  echo "🔐 Processing secret: $SECRET_NAME"

  if gcloud secrets describe "$SECRET_NAME" >/dev/null 2>&1; then
    echo "   🔄 Secret already exists, adding new version"
    echo -n "$VALUE" | gcloud secrets versions add "$SECRET_NAME" --data-file=-
  else
    echo "   🆕 Creating secret"
    echo -n "$VALUE" | gcloud secrets create "$SECRET_NAME" --data-file=-
  fi

done < "$ENV_FILE"

echo "✅ All secrets processed successfully."

