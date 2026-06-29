#!/usr/bin/env node
'use strict';

// Runs `npm audit` and ignores specific advisories that have been reviewed and
// deemed not applicable to this project. Add a GHSA id below with a reason.
//
// Dev dependencies are excluded (--omit=dev): this is a library, so dev tooling
// advisories don't ship to consumers.

var exec = require('child_process').exec;

var excludedAdvisories = [
  'GHSA-w5hq-g745-h8pq' // uuid: buf bounds check, not reachable (uuid.v4 only)
];

exec('npm audit --omit=dev --json', function (error, stdout) {
  // npm audit exits non-zero when vulnerabilities are found; the JSON we need
  // is still on stdout. A truly empty stdout means audit failed to run.
  if (!stdout) {
    console.error('Failed to run npm audit:', error && error.message);
    process.exit(2);
    return;
  }

  var vulnerabilities = JSON.parse(stdout).vulnerabilities || {};

  var auditData = Object.keys(vulnerabilities)
    .reduce(function (advisories, name) {
      var via = vulnerabilities[name].via || [];
      return advisories.concat(via.filter(function (entry) {
        return typeof entry === 'object';
      }));
    }, [])
    .filter(function (advisory) {
      var ghsa = (advisory.url || '').split('/advisories/')[1] || advisory.url;
      return !excludedAdvisories.includes(ghsa);
    });

  if (auditData.length > 0) {
    console.error('Remaining vulnerabilities:', JSON.stringify(auditData, null, 2));
    process.exit(1); // Exit with error if there are unignored vulnerabilities
  } else {
    console.log('No actionable vulnerabilities found');
    process.exit(0); // No error if only ignored vulnerabilities are present
  }
});
