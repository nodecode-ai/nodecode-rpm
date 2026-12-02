# nodecode-rpm

RPM packaging files for [Nodecode](https://nodecode.ai/), an MIT-licensed AI coding agent CLI written in Common Lisp (SBCL).

## Contents

- `nodecode.spec`: RPM spec for `nodecode` `0.1.20` (offline SBCL build, precompiled cell FASLs, `%check` version and `trial` test).
- `nodecode.changes`: RPM changelog in openSUSE `.changes` format.
- `vendor-sources.sh`: Downloads and SHA-256 verifies `nodecode-0.1.20.tar.gz`, the pinned `nodecode-ai/cells` commit archive, and the 49 pure-Lisp Quicklisp `2026-01-01` source archives, then builds a deterministic `nodecode-0.1.20-lisp-vendor.tar.zst` (zero prebuilt binaries).
- `patch-sbcl-2.6.10-ioctl.diff`: Upstream backport of [nodecode-ai/nodecode#616](https://github.com/nodecode-ai/nodecode/pull/616) (`sb-posix:ioctl` for SBCL 2.6.10+).
- `patch-sbcl-2.6.11-name-conflict.diff`: Upstream backport of [nodecode-ai/nodecode#617](https://github.com/nodecode-ai/nodecode/pull/617) (`sb-impl::name-conflict-function` for SBCL 2.6.11+).

## Build offline

Requires `sbcl >= 2.6`, `jq`, `zstd`, `rpm-build`, and runtime shared libraries (`libcrypto.so.3`, `libssl.so.3`, `libsqlite3.so.0`, `libzstd.so.1`).

```sh
./vendor-sources.sh
rpmbuild --define "_sourcedir $PWD" -ba nodecode.spec
```

Tested offline (`--network=none`) on openSUSE Tumbleweed (`SBCL 2.6.11`, `0` `rpmlint` errors, bare-container runtime test passing `nodecode --version` and `nodecode trial` across all shipped cells).

## Links

- Homepage: https://nodecode.ai/
- Upstream source: https://github.com/nodecode-ai/nodecode
- Documentation: https://nodecode.ai/docs/install
