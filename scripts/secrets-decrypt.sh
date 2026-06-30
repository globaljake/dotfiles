#!/bin/bash
set -e

DOTFILES_DIR="$HOME/.dotfiles"
SECRETS_FILE="$DOTFILES_DIR/secrets.tar.age"
SECRETS_SSH="$DOTFILES_DIR/secrets/ssh"
KEY_FILE="$HOME/.age/key.txt"

# Check encrypted file exists
if [ ! -f "$SECRETS_FILE" ]; then
  echo "Error: $SECRETS_FILE does not exist"
  echo "Have you cloned your dotfiles and pushed secrets.tar.age?"
  exit 1
fi

# Check key exists
if [ ! -f "$KEY_FILE" ]; then
  echo "Error: Age key not found at $KEY_FILE"
  echo ""
  echo "You need to restore your age key first."
  echo "Create the file with your secret key:"
  echo "  mkdir -p ~/.age"
  echo "  nano ~/.age/key.txt"
  echo ""
  echo "The key looks like: AGE-SECRET-KEY-1XXXX..."
  exit 1
fi

# Decrypt
echo "Decrypting secrets..."
age -d -i "$KEY_FILE" "$SECRETS_FILE" | tar -xvf - -C "$DOTFILES_DIR"

# Symlink SSH keys to ~/.ssh
echo ""
echo "Symlinking SSH keys..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh

for key in "$SECRETS_SSH"/*; do
  if [ -f "$key" ]; then
    filename=$(basename "$key")
    target="$HOME/.ssh/$filename"

    # Remove existing file/symlink if present
    rm -f "$target"

    # Create symlink
    ln -s "$key" "$target"
    echo "  $filename -> $key"

    # Set permissions (600 for private keys, 644 for .pub)
    if [[ "$filename" == *.pub ]]; then
      chmod 644 "$key"
    else
      chmod 600 "$key"
    fi
  fi
done

echo ""
echo "Done! Secrets restored to: $DOTFILES_DIR/secrets/"
echo "SSH keys symlinked to: ~/.ssh/"
