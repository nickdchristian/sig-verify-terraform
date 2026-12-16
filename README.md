# sig-verify-terraform

Signed Terraform module release demo.

## Defense Model
- **Environment Gate (`release`)**: Requires manual reviewer approval before the release job can obtain a GitHub OIDC token (`id-token: write`) or access signing keys.
- **Keyless Cosign + SLSA Provenance**: Signs `SHA256SUMS` with Sigstore Cosign and generates GitHub SLSA build provenance (`actions/attest-build-provenance`).
- **Verification**: `./verify.sh v0.1.0` verifies the exact signer workflow (`release.yml`) and repository, rejecting artifacts built by unauthorized workflows or forks.
