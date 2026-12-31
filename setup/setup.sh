#!/usr/bin/env bash
# setup/setup.sh
# macOS Equivalent for keytap
# Run from the repository root: bash setup/setup.sh

set -e

# --- Helper Functions ---
print_header() { echo -e "\n\033[1;36m$1\033[0m"; } # Cyan
print_success() { echo -e "\n\033[1;32m$1\033[0m"; } # Green
print_warn() { echo -e "\n\033[1;33m$1\033[0m"; }   # Yellow

# --- 1. Configure Git user info ---
read -rp "Enter your Git user.name: " GIT_NAME
read -rp "Enter your Git user.email: " GIT_EMAIL

if [ -n "$GIT_NAME" ]; then
  git config --global user.name "$GIT_NAME"
fi
if [ -n "$GIT_EMAIL" ]; then
  git config --global user.email "$GIT_EMAIL"
fi

# --- 2. Switch GitHub CLI account (optional) ---
read -rp "Enter your GitHub username for gh auth switch (leave blank to skip): " GH_USER
if [ -n "$GH_USER" ]; then
    if command -v gh &> /dev/null; then
        gh auth switch -u "$GH_USER"
        print_success "Switched GitHub CLI account to $GH_USER"
    else
        print_warn "GitHub CLI (gh) not found. Skipping."
    fi
fi

# --- 3. Set the remote origin URL ---
read -rp "Paste your repo .git URL: " REPO_URL
if [ -n "$REPO_URL" ]; then
  git remote set-url origin "$REPO_URL"
  print_success "Remote origin updated."
fi

# --- 4. Verify remote and status ---
print_header "--- Remote ---"
git remote -v

print_header "--- Git Status ---"
git status --short

# --- 5. Locate the macOS Executable ---
klog_dir="setup/keylogger/macOS"
klog_exe="$klog_dir/key_tap_macos"

# Check if the file exists
if [ ! -f "$klog_exe" ]; then
    print_warn "Warning: key_tap_macos not found at $klog_exe"
    print_warn "Please ensure you have compiled your macOS version and placed it in 'setup/keylogger/macOS/'"
    exit 1
fi

# Make sure it has execution permissions
chmod +x "$klog_exe"

# --- 6. Start the macOS Keylogger ---
print_header "Starting key_tap_macos..."

# Run the executable
exec "$klog_exe"