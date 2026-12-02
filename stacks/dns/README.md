# dns

- Owns: the single `*.apps.jaewonyang.com` A record on Porkbun, pointing at the ingress node's public IP. The apex, `www` and every other record are left alone.
- Applied by CI (`apply.yml`) right after nodes, after the user approves the `production` environment. State lives in `insaeng-tfstate`. Porkbun credentials come from the `PORKBUN_API_KEY` and `PORKBUN_SECRET_KEY` environment variables.
- Reads: the nodes stack's `nodes` output, for `nodes[ingress_node].public_ip`.
