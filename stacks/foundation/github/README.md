# foundation/github

- Owns: the repository's Actions permissions, the `production` environment and its `main`-only deployment policy, the `main` branch ruleset and its required checks, and the Actions variables and the `OCI_OIDC_CLIENT`, `PORKBUN_API_KEY` and `PORKBUN_SECRET_API_KEY` secrets that CI uses. The Porkbun values come from `TF_VAR_porkbun_api_key` and `TF_VAR_porkbun_secret_api_key`.
- Applied by hand by the user with `scripts/tf.sh`, after foundation/tailscale. State lives in `insaeng-tfstate-foundation`.
- Reads: foundation/oci state (`ci_client_id`, `ci_client_secret`, `ci_domain_url`) and foundation/tailscale state (`plan_identity_id`, `plan_audience`, `apply_identity_id`, `apply_audience`).
