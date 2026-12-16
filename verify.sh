#!/usr/bin/env bash
set -euo pipefail

OWNER="nickdchristian"
REPO="${OWNER}/sig-verify-terraform"
VERSION="${1:?Usage: $0 <version> (e.g. 0.2.0)}"
VERSION="${VERSION#v}"
OCI_REF="ghcr.io/${OWNER}/modules/sig-verify-terraform:${VERSION}"

echo "==> 1. Verifying GitHub SLSA Build Provenance for ${OCI_REF}..."
gh attestation verify "oci://${OCI_REF}" \
  --repo "${REPO}" \
  --signer-workflow "${REPO}/.github/workflows/release.yml"

echo "==> 2. Verifying Cosign signature for ${OCI_REF}..."
if command -v cosign >/dev/null 2>&1; then
  cosign verify "${OCI_REF}" \
    --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
    --certificate-identity-regexp "^https://github\.com/${REPO}/\.github/workflows/release\.yml@"
else
  echo "cosign not installed locally; skipping cosign verify (install via: brew install cosign)"
fi

echo "SUCCESS: OpenTofu OCI module ${OCI_REF} is authentic and signed by ${REPO}/release.yml"
