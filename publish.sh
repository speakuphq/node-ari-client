#!/bin/bash
set -x
npm config set //registry.npmjs.org/:_authToken ${NPM_PUBLISHER_TOKEN}
CURRENT_VERSION=$(grep -o '"version": "[^"]*"' package.json | cut -d'"' -f4)

if [ "$IS_TEST_BUILD" = true ]; then
  SHORT_COMMIT=$(git rev-parse --short HEAD)
  VERSION="${CURRENT_VERSION}-dev-${SHORT_COMMIT}"
else
  VERSION=$CURRENT_VERSION
fi

npm version $VERSION && npm publish --verbose