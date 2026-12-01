# node-bootstrap

- Owns: no resources. It renders the cloud-init config that installs Tailscale, joins the tailnet with the one-time auth key, and formats and mounts the data disk at `/data`.
- Called by [`modules/oci-node`](../oci-node), so it is applied with [`stacks/nodes`](../../stacks/nodes).
- Inputs: `name`, `ts_auth_key`, `data_device`, `extra_parts` (optional list of `{ filename, content }` `#cloud-config` parts, default `[]`). Outputs: `user_data` (multipart MIME), `user_data_base64`.
- Merge contract: the base config is part `base.yaml`; every extra part follows it with merge type `list(append)+dict(no_replace,recurse_dict,recurse_list)+str()`, forced by this module, so extra parts can only add to the base config, never replace it.
