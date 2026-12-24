%global kver @KVER@
%global arch_kver %(echo %{kver} | sed 's/\\.fc/.hibernate.fc/').x86_64

Name:       fedora-kernel-hibernate-sb
Version:    %(echo %{kver} | cut -d- -f1)
Release:    %(echo %{kver} | cut -d- -f2 | cut -d. -f1).1%{?dist}
Summary:    Hibernation kernel for Secure Boot, with signing tools
License:    GPL-2.0-only
URL:        https://github.com/vj-unix/fedora-kernel-hibernate-sb
Source0:    95-hibernate-sign.install
Source1:    hibernate-kernel-setup
BuildArch:  noarch

Requires:   kernel-uname-r = %{arch_kver}
Requires:   kernel-modules-uname-r = %{arch_kver}
Requires:   kernel-modules-extra-uname-r = %{arch_kver}
Requires:   kernel-devel-uname-r = %{arch_kver}
Requires:   sbsigntools mokutil openssl grubby

%description
Installs the hibernation kernel and signs it with your own key.
Unofficial, and it relaxes kernel lockdown.

%install
install -Dm755 %{SOURCE0} %{buildroot}%{_prefix}/lib/kernel/install.d/95-hibernate-sign.install
install -Dm755 %{SOURCE1} %{buildroot}%{_sbindir}/hibernate-kernel-setup

%posttrans
echo "Run: sudo hibernate-kernel-setup (before rebooting)"

%files
%{_prefix}/lib/kernel/install.d/95-hibernate-sign.install
%{_sbindir}/hibernate-kernel-setup
