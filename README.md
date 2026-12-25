# fedora-kernel-hibernate-sb

Unofficial Fedora 45 (x86_64) kernels that allow hibernation while Secure Boot is on, distributed through [Fedora COPR](https://copr.fedorainfracloud.org/coprs/vjgamz04/fedora-kernel-hibernate-sb/). Not affiliated with or supported by Fedora. **Use at your own risk.**

## Risks

- **Weaker security.** The patch relaxes kernel lockdown. Someone with root on the running system could tamper with the hibernation image and run code inside the kernel on resume. Disk encryption protects the image while the machine is off, but not while the kernel is running.
- **Trust.** As this is a modified kernel, it runs with full control of your machine. I can assure you that this is safe from malware, but you can always fork or maintain your own version if you don't trust this.
- **Signing key.** Your key is stored without a passphrase so new kernels can be signed automatically. Anyone with root can use it.
- **Boot or data loss.** A kernel may fail to boot or resume. Back up first and keep a stock Fedora kernel installed.
- **Delayed updates.** Builds can lag behind Fedora’s security updates, or stop if the patch no longer applies.
- **Memory on disk.** The hibernation image contains passwords and keys. Use full disk encryption, including your swapfile/partition. Without this, there is no point because an attacker could change your hibernate image while the computer is offline.

## Install

```bash
sudo dnf copr enable vj-unix/fedora-kernel-hibernate-sb
sudo dnf install fedora-kernel-hibernate-sb
sudo hibernate-kernel-setup
sudo reboot
```

On first setup, choose a one-time password when asked. At the blue MOK Manager screen after rebooting, select **Enroll MOK** and enter it.

## Set up swap and resume

The package does not do this. You need a disk-backed swap file or partition, ideally at least as large as your RAM, and the dracut `resume` module. Fedora’s zram swap cannot hold a hibernation image. Follow a guide that matches your disk layout, rebuild the initramfs and reboot.

## Test

```bash
uname -r                # contains "hibernate"
mokutil --sb-state      # SecureBoot enabled
cat /sys/power/state    # lists "disk"
```

With nothing unsaved, run `systemctl hibernate`, wait for power-off and turn the machine on again.

## Updates

Run `sudo dnf upgrade` as usual. Before rebooting into a new kernel, check its signature:

```bash
sudo sbverify --cert /etc/hibernate-kernel/cert.pem /boot/vmlinuz-VERSION
```

If a newer stock kernel becomes the default before a matching build arrives, pick the `.hibernate` kernel in the boot menu.

## Uninstall

Boot a stock Fedora kernel, then:

```bash
sudo dnf copr disable vjgamz04/fedora-kernel-hibernate-sb
sudo dnf remove fedora-kernel-hibernate-sb 'kernel*hibernate*'
```

Your key stays in `/etc/hibernate-kernel`.

## How it is built

A nightly GitHub Actions job (`.github/workflows/copr.yml`) runs `srpm.sh`, which patches Fedora’s kernel source package and submits it to COPR together with the metapackage in `meta/`.

## Credits and license

The patch comes from [this gist](https://gist.github.com/kelvie/917d456cb572325aae8e3bd94a9c1350) by kelvie, using VinVel’s 7.1.13 update. Kernel sources come from [Fedora Koji](https://koji.fedoraproject.org/koji/packageinfo?packageID=8). Licensed under GPL-2.0-only.
