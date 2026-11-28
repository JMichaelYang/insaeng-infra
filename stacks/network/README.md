# network

- Owns: the `insaeng` VCN, its internet gateway, default route table, default security list and public subnet, through [`modules/oci-network`](../../modules/oci-network).
- Applied by CI (`apply.yml`) after the user approves the `production` environment. State lives in `insaeng-tfstate`.
- Reads: no remote state. The nodes stack reads its `subnet_id` output.
