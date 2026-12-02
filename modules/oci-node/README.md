# oci-node

- Owns: one Ubuntu A1 instance, its attachment to a data volume, and a stop of the instance before it is destroyed. Its boot config comes from [`modules/node-bootstrap`](../node-bootstrap).
- Called by [`stacks/nodes`](../../stacks/nodes), once per node.
- Inputs: `name`, `size`, `boot_volume_gb`, `ts_auth_key`, `ts_auth_key_invalid`, `compartment_id`, `subnet_id`, `volume_id`, `generation`, `freeform_tags`, `extra_parts` (optional list of `{ filename, content }` `#cloud-config` parts passed to node-bootstrap, default `[]`). Outputs: `hostname`, `id`.
