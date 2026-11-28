# tailnet

- Owns: the tailnet policy file, with its tag owners, grants, Tailscale SSH rules and policy tests, and the DNS preferences with MagicDNS on.
- Applied by CI (`apply.yml`) after the user approves the `production` environment. State lives in `insaeng-tfstate`.
- Reads: no remote state.
