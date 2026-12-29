# Myu Cydia Repository

Public APT repository for iOS jailbreak packages.

**Repository URL:** https://myudreemurr-dev.github.io/MyuREPO/

## Supported package architectures

- `iphoneos-arm` (32-bit)
- `iphoneos-arm64` (64-bit)

> Supporting both architectures does not make one package compatible with both. Each .deb must declare the correct `Architecture` in its Debian control metadata and be built for the target architecture.

## Add packages

1. Put your `.deb` files in `pool/main/`.
2. Run `tools/update-repo.sh` from the repository root in an environment with `dpkg-dev` and `gzip` installed.
3. Commit and push the generated index files under `dists/stable/`.

The GitHub Actions workflow also regenerates the indexes and deploys the site on every push to `main`.

## Add the source to a package manager

```
https://myudreemurr-dev.github.io/MyuREPO/
```

The initial repository contains no packages. The APT indexes are intentionally empty until you add a .deb.
