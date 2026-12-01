# k3s

- Owns: no resources. It renders a cloud-init part that downloads a pinned k3s release, checks it against a pinned sha256, installs it with `kubectl` and `crictl` links, and runs one `k3s server` on its default sqlite datastore.
- Called by no stack yet.
- Inputs: `k3s_version`, `sha256`. Outputs: `part`.
- arm64 only: it installs the release's `k3s-arm64` binary, so `sha256` is that binary's line in the release's `sha256sum-arm64.txt`.
- Terraform owns the version, and a node installs it only on first boot. To upgrade, bump `k3s_version`, `sha256` and the node's `generation` together, one minor release at a time.
