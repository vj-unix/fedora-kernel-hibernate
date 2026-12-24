#!/bin/bash
set -euxo pipefail

dnf install -y fedpkg fedora-packager rpmdevtools koji 'dnf5-command(builddep)'
dnf install -y libkcapi-hmaccalc
sha512hmac /etc/os-release

TOP=/build/rpmbuild
mkdir -p $TOP/{SOURCES,SPECS} /work/out
cd /build
koji download-build --arch=src kernel-$KVER
rpm -Uvh --define "_topdir $TOP" kernel-$KVER.src.rpm
rm kernel-$KVER.src.rpm

cp /work/0001-lockdown-hibernate.patch $TOP/SOURCES/
cd $TOP/SPECS
sed -i '/^Patch999999/i Patch2: 0001-lockdown-hibernate.patch' kernel.spec
sed -i '/^ApplyOptionalPatch linux-kernel-test.patch/i ApplyOptionalPatch 0001-lockdown-hibernate.patch' kernel.spec
sed -i 's/^# define buildid .local/%define buildid .hibernate/' kernel.spec
sed -i 's/%global signkernel 1/%global signkernel 0/' kernel.spec

# Fail early if an edit did not match
grep -q '^Patch2: 0001-lockdown' kernel.spec
grep -q '^ApplyOptionalPatch 0001-lockdown' kernel.spec
grep -q '^%define buildid .hibernate' kernel.spec

dnf builddep -y --define "_topdir $TOP" kernel.spec

dnf upgrade -y --refresh zstd libzstd
zstd --version
rpmbuild -bb --define "_topdir $TOP" --with baseonly --without debuginfo --without efiuki --target=x86_64 kernel.spec

cd $TOP/RPMS/x86_64
cp kernel-{,core-,modules-,modules-core-}${KVER%.fc*}.hibernate.*.rpm /work/out/
