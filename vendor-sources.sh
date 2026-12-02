#!/usr/bin/env bash
# Produce Nodecode's offline sources for OpenMandriva Cooker (ABF builds without network).
# Rule: zero prebuilt binaries. Packs pure Common Lisp source archives from Quicklisp 2026-01-01
# (49 projects, SHA-256 verified) plus upstream nodecode and cells tarballs.
set -euo pipefail

VERSION="${1:-0.1.20}"
CELLS_COMMIT="b8c5dccdf49b37e176f6eb9e63e6bbda3db1fadd"
HERE="$(cd "$(dirname "$0")" && pwd)"
CACHE="${QL_ARCHIVE_CACHE:-}"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

fetch_verified() {
  local url="$1" out="$2" sha="$3"
  local base="$(basename "$out")"
  if [ ! -f "$out" ]; then
    if [ -n "$CACHE" ] && [ -f "$CACHE/$base" ]; then
      cp "$CACHE/$base" "$out"
    else
      curl -fsSL -o "$out" "$url"
    fi
  fi
  printf "%s  %s\n" "$sha" "$out" | sha256sum -c - >/dev/null
}

fetch_verified "https://github.com/nodecode-ai/nodecode/archive/refs/tags/v${VERSION}.tar.gz" \
  "$HERE/nodecode-${VERSION}.tar.gz" \
  "b9838ce0ee0c21788f10f8951f8b3f2faa87e8b1117d7b984ef02a790339830c"

fetch_verified "https://github.com/nodecode-ai/cells/archive/${CELLS_COMMIT}.tar.gz" \
  "$HERE/cells-${CELLS_COMMIT}.tar.gz" \
  "2d0908daf8cb3f266cd60b48dac9570cc41707b8ccd98f7a7aae7e95352746f5"

mkdir -p "$WORKDIR/dl" "$WORKDIR/lisp-vendor"
while read -r sha url; do
  [ -z "$sha" ] && continue
  base="$(basename "$url")"
  fetch_verified "$url" "$WORKDIR/dl/$base" "$sha"
  tar -xzf "$WORKDIR/dl/$base" -C "$WORKDIR/lisp-vendor"
done <<'EOF'
dcdfc5bac229a952358dfe661f0860e8a02480e406d0d95dee4300cdc3d45b31 https://beta.quicklisp.org/archive/alexandria/2024-10-12/alexandria-20241012-git.tgz
e30d399fdcdf6f540ba28185fb6d9e3ebb4219c1df314d861ef3ed26be38d08d https://beta.quicklisp.org/archive/babel/2026-01-01/babel-20260101-git.tgz
7646fe243a5f12274e7d3296b03b178c12c21d03f8eab4805147d6f1ecac3024 https://beta.quicklisp.org/archive/bordeaux-threads/2024-10-12/bordeaux-threads-v0.9.4.tgz
c4935fbb8ed96a062e9f2315f6566b53d3ec90a1d00c001cac908d242a8d84e6 https://beta.quicklisp.org/archive/cffi/2026-01-01/cffi-20260101-git.tgz
7aac674e6a528fe65b67ca5538459a15f696237a0770b4ef7bf9239bf54f3ab8 https://beta.quicklisp.org/archive/chipz/2023-06-18/chipz-20230618-git.tgz
5eb170dc8e25244788fefa54fda0b987d265301f3a76b6e5f9775d6967565c9b https://beta.quicklisp.org/archive/chunga/2026-01-01/chunga-20260101-git.tgz
a64ce3951b1046961b7005b941b2438f65fd0d250996bce0f3bc8f5e8c9b0e6f https://beta.quicklisp.org/archive/cl+ssl/2026-01-01/cl+ssl-20260101-git.tgz
3ff50faf5ddccd409f8954eb70c2d4e76329cc916f070de95f79c7ecf6d3a2f1 https://beta.quicklisp.org/archive/cl-base64/2020-10-16/cl-base64-20201016-git.tgz
086a0b0bf727a11ee8a6171224ca472fd9cc54d63281b44def68cca43832a3c5 https://beta.quicklisp.org/archive/cl-cookie/2024-10-12/cl-cookie-20241012-git.tgz
91faa900b70d369b8646d6d8b5b560d5fe10c10985132290278f8a9c094f4224 https://beta.quicklisp.org/archive/cl-fad/2022-02-20/cl-fad-20220220-git.tgz
530dc77b55709b1930fbd29bbbcc090d5cf53e25045879ebf2722812c0ca4e0a https://beta.quicklisp.org/archive/cl-jpeg/2023-02-14/cl-jpeg-20230214-git.tgz
a9d6a9ca9eb862283f6079856629c8b19254f108fcde065d61f280e7c2c6ec39 https://beta.quicklisp.org/archive/cl-ppcre/2025-06-22/cl-ppcre-20250622-git.tgz
b3e68114ead48de09b6042806ef05e8bed7eb7086e0ce9f5afef9d78a050f41f https://beta.quicklisp.org/archive/cl-sqlite/2019-08-13/cl-sqlite-20190813-git.tgz
07a9318732d73b5195b1a442391d10395c7de471f1fe12feedfe71b1edbd51fc https://beta.quicklisp.org/archive/cl-utilities/2010-10-06/cl-utilities-1.2.4.tgz
f4a7fc2259de3ebc23f16d917e281863f8281e6823071425c870652686128f9c https://beta.quicklisp.org/archive/clack/2025-06-22/clack-20250622-git.tgz
bea987c69b906d9a94b5e19e6d3f1665a1646d511f080076637195ed4bc7089f https://beta.quicklisp.org/archive/closer-mop/2026-01-01/closer-mop-20260101-git.tgz
175f83864a3e247334eab8bc8c077843c1b2a72d7577c623bb491a1880367e8f https://beta.quicklisp.org/archive/dexador/2026-01-01/dexador-20260101-git.tgz
bc5db4a6905ed806d10d54791ecec17bd1b6bc243774926cbf19f4526e29db66 https://beta.quicklisp.org/archive/event-emitter/2024-10-12/event-emitter-20241012-git.tgz
2efef765d6994526bf0f7a1d01ff8bc8775749f47139af1abc35a35f4f5273e1 https://beta.quicklisp.org/archive/fast-http/2024-10-12/fast-http-20241012-git.tgz
10199a096de7b443bae12a03cbc6c94e20963f1812219e860af4aa1a930eded5 https://beta.quicklisp.org/archive/fast-io/2022-11-06/fast-io-20221106-git.tgz
b958d597d4eeb2e8be94f4be867751ea7a00042b3c70f0a612211fc7044eda87 https://beta.quicklisp.org/archive/fast-websocket/2024-10-12/fast-websocket-20241012-git.tgz
f0437d3f4432e1ddab720da7de0df277baa7a05ec86fad297e00ec8045a3dd54 https://beta.quicklisp.org/archive/flexi-streams/2024-10-12/flexi-streams-20241012-git.tgz
f294843bb31144034e1370df1634dd74f24e617e3abb9c00c17927eda2ae4f2e https://beta.quicklisp.org/archive/global-vars/2014-11-06/global-vars-20141106-git.tgz
e8202750298a9dea1c0c4ee98d9287ae9e140c5a6286b9f7fbc0f263cdbef319 https://beta.quicklisp.org/archive/hunchentoot/2024-10-12/hunchentoot-v1.3.1.tgz
aca83a155272ba217fc9ae14316cf5b0000b19e4a2fe056e42ffe0b293923061 https://beta.quicklisp.org/archive/idna/2012-01-07/idna-20120107-git.tgz
f731a1d4d4377d1eba9f13cf4200743698ae2dea28053890e0f145a403ea988b https://beta.quicklisp.org/archive/ironclad/2024-10-12/ironclad-v0.61.tgz
f3215e4bcfe6156bfe565b2a15ff432dd5257cb2fd90549cbe385fe425a0a669 https://beta.quicklisp.org/archive/iterate/2026-01-01/iterate-release-d27d7ff4-git.tgz
cbb92acad0966d151eca8f874374ce5caaef3f0270ff51f3a947b469dbacb4fa https://beta.quicklisp.org/archive/lack/2026-01-01/lack-20260101-git.tgz
6f476b13e7aa9e7a0fd81b527cd3771bca73ce16b025256df935a8f2ef063351 https://beta.quicklisp.org/archive/local-time/2026-01-01/local-time-20260101-git.tgz
9bfde89ed7e0464204b66b9b9f6699d4234aeabe1d00695d711d993bf8a2719a https://beta.quicklisp.org/archive/md5/2021-06-30/md5-20210630-git.tgz
12bccfac48ae29b9004db42fd5159c1c36360c6ef9b5562315fc31d9713dd488 https://beta.quicklisp.org/archive/proc-parse/2019-08-13/proc-parse-20190813-git.tgz
89d769dd531848392c707bea3aa5d9ef0965f9983fda32140c68323d743edcaa https://beta.quicklisp.org/archive/quri/2026-01-01/quri-20260101-git.tgz
63fc3346a0bae5acd3c9d1cd658947f45a4f869b762a51d70882728169defbe4 https://beta.quicklisp.org/archive/rfc2388/2018-08-31/rfc2388-20180831-git.tgz
1da8fc6ee41372e0fbf2ac70af19f085bac68077dfb3bd3a77432525ea1abd7a https://beta.quicklisp.org/archive/salza2/2021-10-20/salza2-2.1.tgz
88e9ca4842da3ab929aab6467af6ce4ed115bf579b6a3c908ef43d5d2eb3ecdd https://beta.quicklisp.org/archive/sha1/2021-10-20/sha1-20211020-git.tgz
5d13061220e194ed760ede433d981c7f633ff849cd774e673f239eba9817ba44 https://beta.quicklisp.org/archive/shasht/2026-01-01/shasht-20260101-git.tgz
d55fc6dcc24e286daaad65cd9936a841ff69b0eabf662215752b80bb14b47ebe https://beta.quicklisp.org/archive/slime/2026-01-01/slime-v2.32.tgz
dbb68fa723b98e0461ed953fcb5b17b90259559f633bce80dd2972ab2bd1456c https://beta.quicklisp.org/archive/smart-buffer/2021-10-20/smart-buffer-20211020-git.tgz
ca47962ad1e2275e9c9092abedb392459c93b25b1f6f0565057e715bfa6dd274 https://beta.quicklisp.org/archive/split-sequence/2021-05-31/split-sequence-v2.0.1.tgz
a6854338f83af33ee9bcb0d79af82bcaca795bec4de4d4011f86404fc70b5e36 https://beta.quicklisp.org/archive/static-vectors/2024-10-12/static-vectors-v1.9.3.tgz
e34a3355ca15c2e0ed84160046c2b16680a7e8b164d67d5a049656786af6c84f https://beta.quicklisp.org/archive/trivial-backtrace/2023-02-14/trivial-backtrace-20230214-git.tgz
3027adc493afca402ac56f9cb46cda8889b1ddc9aee1073e68de8624481a8da0 https://beta.quicklisp.org/archive/trivial-do/2022-03-31/trivial-do-20220331-git.tgz
d8c9686e0425ea6f2cc8e18139a80bb082c44a23ac68fd455e5c74848b42257a https://beta.quicklisp.org/archive/trivial-features/2025-06-22/trivial-features-20250622-git.tgz
b29529bc3615ef373bcd8705b991709939dbcdf1071da494b1bf8e33c46d006a https://beta.quicklisp.org/archive/trivial-garbage/2023-10-21/trivial-garbage-20231021-git.tgz
be7c33e82fdc8f4834b93b697df98a3b06486e6492928841dc26bb824d091cca https://beta.quicklisp.org/archive/trivial-gray-streams/2024-10-12/trivial-gray-streams-20241012-git.tgz
ca89db66f13011bede08ff0a4c9b1db18f746a54ce210912eebb6e6bb9d5dfd5 https://beta.quicklisp.org/archive/trivial-mimes/2026-01-01/trivial-mimes-20260101-git.tgz
36759258e392359aa88fb026009949dadd2d46b108492dece1b90d937cf873e7 https://beta.quicklisp.org/archive/usocket/2026-01-01/usocket-0.8.9.tgz
f4ac390ed40b7d0f588f22cb145e5725c512c07346e28f96f3eb628df1a95f07 https://beta.quicklisp.org/archive/websocket-driver/2026-01-01/websocket-driver-20260101-git.tgz
b42a8ed44011d779b2fdc5f409195017d703f0e8cd1387e7f6f02405271fa6aa https://beta.quicklisp.org/archive/xsubseq/2017-08-30/xsubseq-20170830-git.tgz
EOF

# Safety check: ensure zero prebuilt binaries exist in the Lisp vendor tree.
find "$WORKDIR/lisp-vendor" -type f \( \
  -name "*.so" -o -name "*.so.*" -o -name "*.dll" -o -name "*.dylib" -o \
  -name "*.exe" -o -name "*.o" -o -name "*.a" -o -name "*.fasl" \
\) -delete

OUT="$HERE/nodecode-${VERSION}-lisp-vendor.tar.zst"
tar --sort=name --mtime="UTC 2026-01-01" --owner=0 --group=0 --numeric-owner \
  -C "$WORKDIR" -cf - lisp-vendor | zstd -19 -T0 -f -o "$OUT"
sha256sum "$HERE/nodecode-${VERSION}.tar.gz" "$HERE/cells-${CELLS_COMMIT}.tar.gz" "$OUT"
