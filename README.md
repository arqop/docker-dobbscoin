# ARQOP Dobbscoin container

This repository builds upstream Dobbscoin Core **EndTimes 0.21.2**, verified against the SHA-256 published with the official release: <https://git.subgenius.finance/SubGeniusFinance/dobbscoin-source/releases/tag/v0.21.2>.

GitHub Actions publishes `ghcr.io/arqop/dobbscoin:0.21.2-arqop2` for `linux/amd64`. The image has wallet support enabled. Core 0.21 does not create a wallet automatically; create one explicitly only after choosing a passphrase and backup plan. Encrypt and back up the wallet before funding it. The container config supplies RPC credentials from Docker secrets and restricts RPC to the private Compose backend. AuxPoW mining is not enabled; pool software must be configured separately and tested before use.

## Build verification

The Dockerfile downloads the official v0.21.2 daemon archive and verifies its published SHA-256 before installing it. GitHub Actions builds and publishes on pushes to `main` and version tags. For a local build:

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/dobbscoin:0.21.2-arqop2 .
```

## Elias data upgrade

The original v0.14 chain data remains in `dobbscoin-data/`; v0.21.2 uses `dobbscoin-data-0.21.2/`. The new directory was copied from the stopped old node. v0.21.2 required one startup with `-upgradechainstate` to convert the copied UTXO database; the flag was removed after conversion. Keep the old directory for rollback, and never point a v0.14 daemon at the converted directory. The v0.21.2 data directory is owned by UID 10001 and restricted to mode 0700.

The Compose file contains Elias-specific networking and remains on the host rather than in this public build repository.
