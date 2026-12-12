#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1

check() { # $1 = folders, $2 = forbidden import (regex), $3 = rule
  grep -rnE "^import .*($2)" $1 2>/dev/null | sed "s|\$|   <- $3|"
}

check "lib/features/*/model" \
  "package:flutter/|package:http/|package:provider/|/data/|/state/|/ui/|api_client.dart" \
  "model must be plain Dart"

check "lib/features/*/state" \
  "package:flutter/material.dart|package:flutter/widgets.dart|package:http/|/ui/|api_client.dart" \
  "state must not know widgets or http"

check "lib/features/*/ui" \
  "package:http/|api_client.dart|/data/" \
  "ui talks to state, not to http or repositories"

check "lib/core" \
  "package:shelfmates/features/" \
  "core must not depend on features"

exit 0
