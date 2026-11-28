# foundation/tailscale

- Owns: two Tailscale federated identities for GitHub Actions, a read-only one for plan and one for production apply that can tag devices `tag:server`.
- Applied by hand by the user with `scripts/tf.sh`, after foundation/oci. State lives in `insaeng-tfstate-foundation`.
- Reads: no remote state.
