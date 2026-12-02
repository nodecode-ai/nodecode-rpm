#
# spec file for package nodecode
#
# Copyright (c) 2026 Foresight Labs
#
# All modifications and additions to the file contributed by third parties
# remain the property of their copyright owners, unless otherwise agreed
# upon. The license for this file, and modifications and additions to the
# file, is the same license as for the pristine package itself (unless the
# license for the pristine package is not an Open Source License, in which
# case the license is the MIT License). An "Open Source License" is a
# license that conforms to the Open Source Definition (Version 1.9)
# published by the Open Source Initiative.

# Nodecode builds an SBCL standalone image (runtime + appended Lisp core
# trailer past ELF sections). Stripping ELF sections corrupts the core
# trailer, so debuginfo generation and ELF stripping are disabled.
%global debug_package %{nil}
%global _enable_debug_packages %{nil}
%global __strip /bin/true

%define cells_commit b8c5dccdf49b37e176f6eb9e63e6bbda3db1fadd
%define nodecode_commit cd3f6f56f

Name:           nodecode
Version:        0.1.20
Release:        0
Summary:        Self-modifying AI coding agent CLI written in Common Lisp
License:        MIT AND BSD-2-Clause AND BSD-3-Clause AND Apache-2.0 AND Zlib AND FSFAP
Group:          Development/Tools/Other
URL:            https://nodecode.ai/
Source0:        https://github.com/nodecode-ai/nodecode/archive/refs/tags/v%{version}/%{name}-%{version}.tar.gz
Source1:        https://github.com/nodecode-ai/cells/archive/%{cells_commit}/cells-%{cells_commit}.tar.gz
Source2:        %{name}-%{version}-lisp-vendor.tar.zst
Source3:        vendor-sources.sh
# Upstream PR #616 (df14290c): SBCL 2.6.10 removed sb-unix:unix-ioctl
Patch0:         patch-sbcl-2.6.10-ioctl.diff
# Upstream PR #617 (deb52a80): SBCL 2.6.11 unexported sb-ext:name-conflict-function
Patch1:         patch-sbcl-2.6.11-name-conflict.diff
ExclusiveArch:  x86_64 aarch64
BuildRequires:  jq
BuildRequires:  libcrypto.so.3()(64bit)
BuildRequires:  libsqlite3.so.0()(64bit)
BuildRequires:  libssl.so.3()(64bit)
BuildRequires:  libzstd.so.1()(64bit)
BuildRequires:  sbcl >= 2.6
BuildRequires:  zstd
# Loaded dynamically at runtime via CFFI (dlopen), not ELF DT_NEEDED
Requires:       ca-certificates
Requires:       libcrypto.so.3()(64bit)
Requires:       libsqlite3.so.0()(64bit)
Requires:       libssl.so.3()(64bit)
Recommends:     git

%description
Nodecode is an open-source AI coding agent written in Common Lisp (SBCL).
It runs locally as a single persistent process with a terminal UI, MCP client
and server support, local or remote LLM providers, and self-extending cells.

%prep
%autosetup -p1 -a2
tar -xzf %{SOURCE1}

expected_cells_commit="$(jq -r '.commit' cells/bundle.json)"
if [ "$expected_cells_commit" != "%{cells_commit}" ]; then
    echo "cells/bundle.json commit ($expected_cells_commit) != %{cells_commit}" >&2
    exit 1
fi
bundle_git="$(jq -r '.git' cells/bundle.json)"
jq -r '.cells | to_entries[] | "\(.key)\t\(.value)"' cells/bundle.json | \
while IFS=$'\t' read -r local_rel hub_rel; do
    dst="cells/${local_rel}"
    mkdir -p "$(dirname "$dst")"
    rm -rf "$dst"
    cp -a "cells-%{cells_commit}/${hub_rel}" "$dst"
    printf '%s\n%s\n%s\n' "$bundle_git" "%{cells_commit}" "$hub_rel" > "$dst/.bundle"
done

%build
export HOME="$PWD/.build-home"
export XDG_CACHE_HOME="$PWD/.build-cache"
export TMPDIR="$PWD/.build-tmp"
export NODECODE_BUILD_COMMIT="%{nodecode_commit}"
mkdir -p "$HOME" "$XDG_CACHE_HOME" "$TMPDIR"

export CL_SOURCE_REGISTRY="$PWD:$PWD/cells/context/:$PWD/lisp-vendor//:"

sbcl --dynamic-space-size 4096 --control-stack-size 8MB \
    --noinform --no-sysinit --no-userinit --non-interactive \
    --eval '(require :asdf)' \
    --eval '(asdf:make :nodecode/bin :force (list "nodecode/bin"))'

test -s ./nodecode && test -x ./nodecode

rm -rf _stage
mkdir -p _stage/src
cp -a ./nodecode _stage/nodecode
cp -a ./src _stage/src/src
cp -a ./cells _stage/src/cells
cp -a ./nodecode.asd _stage/src/nodecode.asd
find _stage/src/cells -type d -name test -prune -exec rm -rf {} +

tools/build/compile-cells.sh _stage/nodecode _stage/src/cells _stage/src/fasl

%install
export DONT_STRIP=1
install -dm 755 %{buildroot}%{_libexecdir}/%{name}
cp -a _stage/nodecode %{buildroot}%{_libexecdir}/%{name}/%{name}
cp -a _stage/src %{buildroot}%{_libexecdir}/%{name}/src
chmod -R go-w %{buildroot}%{_libexecdir}/%{name}
find %{buildroot}%{_libexecdir}/%{name}/src/cells -type f -name '*.py' -exec sed -i '1{/^#!\/usr\/bin\/env python/d}' {} +

install -dm 755 %{buildroot}%{_bindir}
ln -s ../libexec/%{name}/%{name} %{buildroot}%{_bindir}/%{name}

%check
ver="$(%{buildroot}%{_bindir}/%{name} --version)"
echo "Built version: $ver"
echo "$ver" | grep -q "nodecode %{version}"

thome="$(mktemp -d)"
trap 'rm -rf "$thome"' EXIT
mkdir -p "$thome/.nodecode/cells"
ln -s "%{buildroot}%{_libexecdir}/%{name}/src/cells/context" "$thome/.nodecode/cells/context"
score="$(printf '(progn (let ((db (sqlite:connect ":memory:"))) (sqlite:disconnect db)) (if (and (plusp (length (nodecode.kernel::cells))) (every (lambda (c) (eq (nodecode.kernel::cell-state c) :loaded)) (nodecode.kernel::cells))) 1 0))' \
    | HOME="$thome" NODECODE_HOME="$thome/.nodecode" \
      XDG_CACHE_HOME="$thome/.cache" XDG_DATA_HOME="$thome/.local/share" \
      XDG_CONFIG_HOME="$thome/.config" \
      %{buildroot}%{_bindir}/%{name} trial | sed -n 's/^nodecode-trial-score //p')"
echo "Trial score: $score"
test "$score" = "1"

%files
%license LICENSE NOTICE
%doc README.md SECURITY.md
%{_bindir}/%{name}
%{_libexecdir}/%{name}

%changelog
* Wed Dec 02 2026 Foresight Labs <hi+ops@nodecode.ai> - 0.1.20-0
- Initial package for Nodecode 0.1.20 (offline SBCL build with vendored Quicklisp 2026-01-01 sources and precompiled cell FASLs)
