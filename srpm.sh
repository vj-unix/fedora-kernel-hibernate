#!/bin/bash
set -euo pipefail

dnf install -y koji rpm-build rpmdevtools redhat-rpm-config kernel-srpm-macros copr-cli

TOP=/build/rpmbuild
mkdir -p $TOP /build
cd /build
koji download-build --arch=src kernel-$KVER
rpm -Uvh --define "_topdir $TOP" kernel-$KVER.src.rpm

cp /work/0001-lockdown-hibernate.patch $TOP/SOURCES/
cd $TOP/SPECS
sed -i '/^Patch999999/i Patch2: 0001-lockdown-hibernate.patch' kernel.spec
sed -i '/^ApplyOptionalPatch linux-kernel-test.patch/i ApplyOptionalPatch 0001-lockdown-hibernate.patch' kernel.spec
sed -i 's/^# define buildid .local/%define buildid .hibernate/' kernel.spec
sed -i 's/%global signkernel 1/%global signkernel 0/' kernel.spec
# Same effect as --with baseonly --without debuginfo --without efiuki
sed -i '1i %global _with_baseonly 1\n%global _without_debuginfo 1\n%global _without_efiuki 1' kernel.spec

grep -q '^Patch2: 0001-lockdown' kernel.spec
grep -q '^ApplyOptionalPatch 0001-lockdown' kernel.spec
grep -q '^%define buildid .hibernate' kernel.spec

rpmbuild -bs --define "_topdir $TOP" kernel.spec

mkdir -p ~/.config
(umask 077; printf '%s\n' "$COPR_CONFIG" > ~/.config/copr)
OUT=$(copr-cli build --nowait --timeout 36000 --chroot "fedora-${KVER##*.fc}-x86_64" "$COPR_PROJECT" $TOP/SRPMS/*.src.rpm)
echo "$OUT"
ID=$(echo "$OUT" | awk '/^Created builds:/ {print $3}')

sed "s/@KVER@/$KVER/" /work/meta/fedora-kernel-hibernate-sb.spec > $TOP/SPECS/meta.spec
cp /work/meta/95-hibernate-sign.install /work/meta/hibernate-kernel-setup $TOP/SOURCES/
rpmbuild -bs --define "_topdir $TOP" --define "_srcrpmdir /build/meta" $TOP/SPECS/meta.spec
copr-cli build --nowait --after-build-id "$ID" --chroot "fedora-${KVER##*.fc}-x86_64" "$COPR_PROJECT" /build/meta/*.src.rpm
