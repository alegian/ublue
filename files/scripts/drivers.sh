#!/usr/bin/env bash
set -euo pipefail

# Let DNF keep or switch the base kernel using only the selected bundle.
cd /tmp/akmods
dnf5 install -y --disable-repo='*' --setopt=install_weak_deps=False \
  kernel-rpms/kernel-[0-9]*.rpm kernel-rpms/kernel-core-*.rpm kernel-rpms/kernel-modules-*.rpm \
  rpms/ublue-os/ublue-os-akmods-addons-*.rpm rpms/{kmods,common}/*openrazer*.rpm
dnf5 versionlock add kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra

dnf5 upgrade -y --repo=fedora --repo=updates 'mesa-*.x86_64'

IMAGE_NAME=base /tmp/akmods-rpms/ublue-os/nvidia-install.sh
rm -f /usr/share/vulkan/icd.d/nouveau_icd.*.json
ln -sf libnvidia-ml.so.1 /usr/lib64/libnvidia-ml.so

kernel=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core)
if [[ $kernel == *$'\n'* || ! -f "kernel-rpms/kernel-core-$kernel.rpm" ]]; then
  echo "Expected exactly one kernel matching the mounted bundle; installed: $kernel" >&2
  exit 1
fi
depmod "$kernel"
modinfo -k "$kernel" -F filename nvidia razermouse razerkbd
