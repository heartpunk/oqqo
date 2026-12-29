#!/usr/bin/env bash
set -euo pipefail

exec bazel test --jobs=2 --test_output=all \
  --override_module="ifrl=$OQQO_IFRL_SRC" \
  --override_module="ayxg=$OQQO_AYXG_SRC" \
  //:proof_audit_test
