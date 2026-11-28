# foundation/oci

- Owns: the `insaeng` and `insaeng-state` compartments, the `insaeng-tfstate` and `insaeng-tfstate-foundation` state buckets and their lifecycle rules, the free-tier quota on `insaeng`, the tenancy budget and its alerts, the GitHub Actions token exchange app and trust, and the CI plan and apply policies.
- Applied by hand by the user with `scripts/tf.sh`, first of the foundation stacks. State lives in `insaeng-tfstate-foundation`.
- Reads: no remote state.
