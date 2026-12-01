# k3s

- Inputs: `k3s_version`, `sha256`. Outputs: `part`.
- arm64 only: it installs the release's `k3s-arm64` binary, so `sha256` is that binary's line in the release's `sha256sum-arm64.txt`.
- Terraform owns the version, and a node installs it only on first boot. To upgrade, bump `k3s_version`, `sha256` and the node's `generation` together, one minor release at a time.
