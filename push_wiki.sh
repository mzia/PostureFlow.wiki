#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
echo "[*] Syncing PostureFlow wiki..."
git pull --rebase origin master
git push origin master
echo "[+] Wiki successfully published to https://github.com/mzia/PostureFlow/wiki"
