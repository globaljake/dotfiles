#!/bin/bash
set -e

DOTFILES_DIR="$HOME/.dotfiles"
SECRETS_DIR="$DOTFILES_DIR/secrets"
OUTPUT_FILE="$DOTFILES_DIR/secrets.tar.age"
PUBLIC_KEY="age14nplv3vcvmdys7hswehyj90cr7nu429rg8gyqxp8ywyd9wr999lqtp8z22"

# Check secrets folder exists
if [ ! -d "$SECRETS_DIR" ]; then
  echo "Error: $SECRETS_DIR does not exist"
  exit 1
fi

# Encrypt
echo "Encrypting secrets..."
tar -cvf - -C "$DOTFILES_DIR" secrets | age -r "$PUBLIC_KEY" > "$OUTPUT_FILE"

echo ""
echo "Done! Encrypted to: $OUTPUT_FILE"
echo ""
echo "Next steps:"
echo "  cd ~/.dotfiles"
echo "  git add secrets.tar.age"
echo "  git commit -m 'update secrets'"
echo "  git push"
