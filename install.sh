#!/usr/bin/env bash
# Install/refresh the lnav Kubernetes log setup into ~/.config/lnav.
# Idempotent: safe to re-run after editing any of the source files.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ">> installing lnav formats, url-handler and url-scheme config"
lnav -i \
  "$here/formats/springboot.json" \
  "$here/formats/go-slog.json" \
  "$here/kubectl-url-handler.lnav" \
  "$here/kubectl-oc.json"

echo ">> validating installed configuration"
lnav -C

echo
echo "Done. Try:  lnav 'kubectl://<context>/<namespace>/pod/<name>?follow=false&tail=200'"
echo "k9s plugin: merge k9s/plugins.yaml into ~/.config/k9s/plugins.yaml"
