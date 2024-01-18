#!/bin/bash
set -x
npm config set //registry.npmjs.org/:_authToken ${NPM_PUBLISHER_TOKEN}
CURRENT_VERSION=$(grep -o '"version": "[^"]*"' package.json | cut -d'"' -f4)

if [ "$IS_TEST_BUILD" = true ]; then
  SHORT_COMMIT=$(git rev-parse --short HEAD)
  VERSION="${CURRENT_VERSION}-dev-${SHORT_COMMIT}"
else
  VERSION=$(echo $CURRENT_VERSION | awk -F. '{$2++; if ($2 > 99) {$1++; $2=0}; print $1"."$2"."$3}')
fi

npm version $VERSION && npm publish --verbose