#!/bin/sh

# Copyright (C) 2023-2025 Simon Josefsson <simon@josefsson.org>
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

set -eux

test -n "$CLOUDENV"
test -n "$MACHINE"
test -n "$RELEASE"
test -n "$NRELEASE"

ls -la /dev/fuse || true
capsh --print || true

wget -nv \
     "https://cloud.debian.org/images/cloud/$RELEASE/latest/debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2"
wget -nv \
     "https://cloud.debian.org/images/cloud/$RELEASE/latest/SHA512SUMS"

grep "debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" SHA512SUMS | tee /dev/stdout | sha512sum -c

rm -f SHA256SUMS
echo "# https://cloud.debian.org/images/cloud/$RELEASE/latest/debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" | tee -a SHA256SUMS
sha256sum "debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" | tee -a SHA256SUMS

env LIBGUESTFS_DEBUG=1 LIBGUESTFS_TRACE=1 \
    guestmount -a "debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" -i /mnt

cat /mnt/etc/os-release

SAVEPWD="$PWD"
cd /mnt

DIFFOSKEYRING="diffos-keyring_2025.08.05_all.deb"

URL="http://deb.diffos.org/diffos/pool/$RELEASE/d/diffos-keyring/$DIFFOSKEYRING"
wget -nv "$URL"
echo "1050046210ed0959ac69ab71055b202762246e2a64c1ada60b7b08380791930f  $DIFFOSKEYRING" | sha256sum -c

echo "# $URL" | tee -a SHA256SUMS
sha256sum $DIFFOSKEYRING | tee -a SHA256SUMS

chroot /mnt /usr/bin/dpkg -i /$DIFFOSKEYRING
rm -fv $DIFFOSKEYRING
cd "$SAVEPWD"

rm -fv /mnt/etc/apt/sources.list.d/debian.sources
rm -fv /mnt/etc/apt/mirrors/debian.list
rm -fv /mnt/etc/apt/mirrors/debian-security.list

cat<<EOF | tee /mnt/etc/apt/sources.list.d/diffos.sources
Types: deb
URIs: http://deb.diffos.org/diffos
Suites: diffos-$RELEASE diffos-$RELEASE-updates
Components: main
Signed-By: /usr/share/keyrings/diffos-archive-keyring.gpg

Types: deb
URIs: http://deb.diffos.org/diffos-security
Suites: diffos-$RELEASE-security
Components: main
Signed-By: /usr/share/keyrings/diffos-archive-keyring.gpg
EOF

mv -v /mnt/etc/resolv.conf /mnt/etc/resolv.conf-
cp -v /etc/resolv.conf /mnt/etc/resolv.conf
chroot /mnt apt-get update

(cd /mnt/var/lib/apt/lists/ && grep '^Date:' *Release) | sed -e 's/^/# /'
sha256sum /mnt/var/lib/apt/lists/* | tee -a SHA256SUMS

# FIXME XXX Here is one limit of our approach of upgrading in-place:
#
# Reinstalling a package is not the same as installing it from
# scratch, but let's try at least.
#
# Another problem is that if the Debian image ships a LATER version of
# a package than in our archive, apt does not fail but just proceeds
# with a warning message:
#
# + DEBIAN_FRONTEND=noninteractive apt-get reinstall -q -y base-files
# Reading package lists...
# Building dependency tree...
# Reading state information...
# Reinstallation of base-files is not possible, it cannot be downloaded.
# 0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded.
#
# In that case the package remains not reinstalled at all.

chroot /mnt env DEBIAN_FRONTEND="noninteractive" apt-get reinstall -q -y base-files # XXX $(dpkg --get-selections | awk '{print $1}')

# Sanity check if base-files was upgraded to our version.
grep Diffos /mnt/etc/os-release

# Re-install of base-files doesn't modify /etc/motd by default.
cp -fv /mnt/usr/share/base-files/motd /mnt/etc/motd

rm -rfv /mnt/var/cache/apt/* /mnt/var/lib/apt/lists/*

rm -fv /mnt/etc/resolv.conf
mv -v /mnt/etc/resolv.conf- /mnt/etc/resolv.conf

env LIBGUESTFS_DEBUG=1 LIBGUESTFS_TRACE=1 \
    guestunmount /mnt

ps auxww
# FIXME it seems guestunmount finishes before all background processes
# stopped updating the file?!  Allow some time to hopefully let things
# come to a still before using the file.
sleep 30
ps auxww

mv -v "debian-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" \
   "diffos-$NRELEASE-$CLOUDENV-$MACHINE.qcow2"

sha256sum "diffos-$NRELEASE-$CLOUDENV-$MACHINE.qcow2" | tee -a SHA256SUMS

exit 0
