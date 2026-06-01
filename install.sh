#!/bin/bash
set -e

echo "Building ScrollFix..."
swift build -c release

echo "Installing binary..."
cp .build/release/ScrollFix /usr/local/bin/scroll-fix

echo "Installing LaunchAgent..."
cp com.szymonsadowski.scrollfix.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.szymonsadowski.scrollfix.plist

echo "Done. ScrollFix will start now and on every login."
echo "If prompted, grant Accessibility permission in System Preferences → Privacy & Security → Accessibility."
