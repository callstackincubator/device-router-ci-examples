#!/usr/bin/env bash
set -eu

agent-device connect cloud --platform "$1" --max-minutes 5 --max-usd 0.50 --no-login > /dev/null
agent-device install "$2" --platform "$1"
agent-device open dev.example.smoke
agent-device wait text Continue 15000
agent-device find Continue click
agent-device wait text Success 10000
agent-device screenshot "$1.png"
