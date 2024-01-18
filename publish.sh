#!/bin/bash

npm config set //registry.npmjs.org/:_authToken ${NPM_PUBLISHER_TOKEN}
CURRENT_VERSION=$(grep -o '"version": "[^"]*"' package.json | cut -d'"' -f4)

if [ "$IS_TEST_BUILD" = true ]; then
  SHORT_COMMIT=$(git rev-parse --short HEAD)
  VERSION="${CURRENT_VERSION}-dev-${SHORT_COMMIT}"
  console.log("Publishing version for Test build ${CURRENT_VERSION}")
else
  console.log("Publishing version ${CURRENT_VERSION}")
  VERSION=$CURRENT_VERSION
fi

npm version $VERSION && npm publish