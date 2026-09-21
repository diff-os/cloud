# DiffOS Cloud Images

The [DiffOS Cloud Images](https://codeberg.org/DiffOS/cloud) project
build and publish QCOW2 cloud images with `cloud-init`, for virtual
machine orchestration via [libvirt](https://libvirt.org/) or on cloud
providers.

## Supported images

See the [package
registry](https://gitlab.com/debdistutils/diffos/cloud/-/packages) for
release images, which includes weekly builds of the following
variants:

- diffos-13-generic-amd64.qcow2
- diffos-13-generic-arm64.qcow2
- diffos-13-generic-ppc64el.qcow2
- diffos-13-generic-riscv64.qcow2
- diffos-12-generic-amd64.qcow2
- diffos-12-generic-arm64.qcow2
- diffos-12-generic-ppc64el.qcow2
- diffos-11-generic-amd64.qcow2
- diffos-11-generic-arm64.qcow2

## Usage

```
wget https://gitlab.com/api/v4/projects/74458072/packages/generic/cloud-images/20260921/diffos-13-generic-amd64.qcow2
virt-customize -a diffos-13-generic-amd64.qcow2 --root-password password:MYPASSWD
virt-install --name diffos --os-variant linux2024 --memory 8192 --disk diffos-13-generic-amd64.qcow2 --import
virsh destroy diffos
virsh undefine diffos
```

## Design

The general idea is to take one of the [Debian Official Cloud
Images](https://cloud.debian.org/images/cloud/) and upgrade it using
[libguestfs](https://www.libguestfs.org/) into a DiffOS system, and
publish the modified image.

See the script [prepare.sh](./prepare.sh) for the method, invoked from
[.gitlab-ci.yml](./.gitlab-ci.yml)

## License

Any file in this project is free software: you can redistribute it
and/or modify it under the terms of the GNU Affero General Public
License as published by the Free Software Foundation, either version 3
of the License, or (at your option) any later version.

See the file [COPYING](COPYING) or
[https://www.gnu.org/licenses/agpl-3.0.en.html] for license text.
