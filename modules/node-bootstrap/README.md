# node-bootstrap

- Owns: no resources. It renders the cloud-init config that installs Tailscale, joins the tailnet with the one-time auth key, and formats and mounts the data disk at `/data`.
- Called by [`modules/oci-node`](../oci-node), so it is applied with [`stacks/nodes`](../../stacks/nodes).
- Inputs: `name`, `ts_auth_key`, `data_device`, `extra_parts` (optional list of `{ filename, content }` `#cloud-config` parts, default `[]`). Outputs: `user_data` (multipart MIME), `user_data_base64`.
