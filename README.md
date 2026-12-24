# fedora-kernel-hibernate-sb

Unofficial Fedora Linux 45 (x86_64) kernels, patched to allow hibernation while Secure Boot is on. Not affiliated with or supported by Fedora. **Use at your own risk.**

## Risks

- **Weaker security.** The patch relaxes kernel lockdown. Someone with root access could tamper with the hibernation image as root (only when the computer is online) and run code inside the kernel on resume.
- **Trust.** You are running a kernel built from someone else’s repository with full control of your machine. Forking and building it yourself is safer. Although this is a personal project and I just wanted to share it with others, just like any other piece of software, be cautious.
- **Boot or data problems.** A kernel may fail to boot or resume, and unsaved work can be lost. Back up first and keep a stock Fedora kernel installed.
- **Limited testing and delayed updates.** Do not assume these builds work on your hardware. Security updates can arrive later than Fedora’s, or not at all if a build fails. This project assumes that your computer has hibernation support, which most modern computers have.
- **Memory on disk.** The hibernation image contains your memory, including passwords and keys. Use full disk encryption, including your swap, so that attackers can't modify the hibernation image offline. Otherwise, do not use this.

## What you must do

### 1. Get the kernel

Fork this repository and run **Build hibernate kernel** from the **Actions** tab. You can also download an artifact from this repository while it has not expired (GitHub sign-in required).

### 2. Create and enroll your own key

```bash
sudo dnf install mokutil openssl sbsigntools
mkdir -m 700 ~/mok && cd ~/mok
openssl req -new -x509 -newkey rsa:2048 -keyout key.pem -outform DER -out cert.der -days 3650 -subj "/CN=hibernate-mok/"
openssl x509 -inform DER -in cert.der -out cert.pem
sudo mokutil --import cert.der
sudo reboot
```

In the blue MOK Manager screen, choose **Enroll MOK** and enter the one-time password you set. **Never share or commit `key.pem`.**

### 3. Install and sign

Unzip the artifact into an empty folder and open a terminal there. Set `V` to the version you downloaded.

```bash
V=7.3.10-300.hibernate.fc45.x86_64
sudo dnf install ./*.rpm
K=/boot/vmlinuz-$V
sudo sbsign --key ~/mok/key.pem --cert ~/mok/cert.pem --output $K $K
sudo sbverify --cert ~/mok/cert.pem $K
sudo grubby --args="lockdown_hibernate" --update-kernel=$K
```

Do not reboot until the signature has verified.

### 4. Set up swap and resume

You need a disk-backed swap file or partition, ideally at least as large as your RAM, and the dracut `resume` module. Fedora’s default zram swap cannot hold a hibernation image. Follow a guide that matches your disk layout, then rebuild the initramfs and reboot.

### 5. Test

Check that `uname -r` contains `hibernate` and `cat /sys/power/state` lists `disk`. With nothing unsaved, run `systemctl hibernate` and power the machine back on.

## Automating updates

To build, install and sign new kernels automatically, see [AUTOMATION.md](AUTOMATION.md). Read its risks first.

If you set this up, disable the timer with `sudo systemctl disable --now hibernate-kernel.timer` before removing the kernels.

## Removing it

Boot a stock Fedora kernel, then run `sudo dnf remove 'kernel*hibernate*'`.

## Source and credits

The kernels are built from Fedora’s kernel source package of the same version (available from [Koji](https://koji.fedoraproject.org/koji/packageinfo?packageID=8)) using `build.sh` and `0001-lockdown-hibernate.patch`. The patch comes from [this gist](https://gist.github.com/kelvie/917d456cb572325aae8e3bd94a9c1350) by kelvie, using VinVel’s 7.1.13 update. The Linux kernel and changes to it are licensed under GPL-2.0.
