#!/usr/bin/env bash
set -euo pipefail

REPO="nickdchristian/sig-verify-terraform"
VERSION="${1:?Usage: $0 <version-tag> (e.g. v0.1.0)}"
ARCHIVE="sig-verify-terraform-${VERSION}.tar.gz"

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

echo "==> Downloading release assets for ${VERSION}..."
gh release download "${VERSION}" --repo "${REPO}" --dir "${WORKDIR}" \
  --pattern "${ARCHIVE}" \
  --pattern "SHA256SUMS" \
  --pattern "SHA256SUMS.sigstore.json"

echo "==> 1. Verifying GitHub SLSA Build Provenance..."
gh attestation verify "${WORKDIR}/${ARCHIVE}" \
  --repo "${REPO}" \
  --signer-workflow "${REPO}/.github/workflows/release.yml"

echo "==> 2. Verifying Cosign bundle on SHA256SUMS..."
if command -v cosign >/dev/null 2>&1; then
  cosign verify-blob \
    --bundle "${WORKDIR}/SHA256SUMS.sigstore.json" \
    --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
    --certificate-identity-regexp "^https://github\.com/${REPO}/\.github/workflows/release\.yml@" \
    "${WORKDIR}/SHA256SUMS"
else
  echo "cosign not installed locally; skipping cosign verify-blob (install via: brew install cosign)"
fi

echo "==> 3. Verifying SHA256 checksum..."
(cd "${WORKDIR}" && shasum -a 256 -c SHA256SUMS)

echo "SUCCESS: ${ARCHIVE} is authentic and signed by ${REPO}/release.yml"
