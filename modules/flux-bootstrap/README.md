# flux-bootstrap

- Inputs: `operator_version`, `operator_sha256`, `distribution_version`, `sync`. Outputs: `part`.
- Needs the `k3s` module's part on the same node. `operator_sha256` is the `install.yaml` line in the release's `flux-operator_<version>_checksums.txt`.
- It installs the Flux Operator and the `flux-system/flux` FluxInstance only while that FluxInstance does not exist. After that the platform repo owns Flux, so the bootstrap never reverts platform changes and Flux upgrades never need a node rebuild.
