# oci-network

- Owns: a VCN, its internet gateway, default route table, default security list and one public subnet.
- Called by [`stacks/network`](../../stacks/network).
- Inputs: `compartment_id`, `name`, `cidr_block`, `freeform_tags`. Outputs: `vcn_id`, `subnet_id`.
