#!/bin/sh
# Runs on Xcode Cloud right after it clones the repo, from ios/ci_scripts.
# PetHomepage.xcodeproj is generated from project.yml and not committed, so create it here.
set -e

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1
brew install xcodegen

cd "$(dirname "$0")/.."

# Give the app and the widget extension the same build number; App Store Connect warns when
# they differ.
if [ -n "$CI_BUILD_NUMBER" ]; then
  sed -i '' "s/CURRENT_PROJECT_VERSION: \"1\"/CURRENT_PROJECT_VERSION: \"$CI_BUILD_NUMBER\"/" project.yml
  grep -q "CURRENT_PROJECT_VERSION: \"$CI_BUILD_NUMBER\"" project.yml
fi

xcodegen generate
