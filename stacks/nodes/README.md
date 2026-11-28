# nodes

- Owns: the data block volumes, a one-time Tailscale auth key per node, each node's instance through [`modules/oci-node`](../../modules/oci-node), and the removal of a node's Tailscale device when the node is destroyed.
- Applied by CI (`apply.yml`) after the user approves the `production` environment. State lives in `insaeng-tfstate`.
- Reads: network state (`subnet_id`).
