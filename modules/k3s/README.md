# k3s

- Inputs: `k3s_version`, `sha256`. Outputs: `part`.
- arm64 only: it installs the release's `k3s-arm64` binary, so `sha256` is that binary's line in the release's `sha256sum-arm64.txt`.
- Terraform owns the version, and a node installs it only on first boot. To upgrade, bump `k3s_version`, `sha256` and the node's `generation` together, one minor release at a time.
- Base contract: it needs `/data` mounted and `tailscale0` up, both provided by `modules/node-bootstrap`. `k3s.service` starts after `data.mount` and `tailscale-join.service`, and its `k3s-prestart` step fails until `/data` is a mountpoint and `tailscale0` has an IPv4 address, so `Restart=always` retries it until both hold.
- Node identity: `k3s-prestart` links `/etc/rancher/node` to `/data/k3s/node`, so a rebuilt boot volume keeps the node password that the cluster state in `/data/k3s` expects.
