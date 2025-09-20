# DiffOS Cloud Images

This project create and publish Cloud Images for
[DiffOS](https://www.diffos.org/).

## Supported images

See the [package
registry](https://gitlab.com/debdistutils/diffos/cloud/-/packages)
for release images, which includes the following variants:

- diffos-13-generic-amd64.qcow2
- diffos-13-generic-arm64.qcow2
- diffos-13-generic-ppc64el.qcow2
- diffos-13-generic-riscv64.qcow2
- diffos-12-generic-amd64.qcow2
- diffos-12-generic-arm64.qcow2
- diffos-12-generic-ppc64el.qcow2
- diffos-11-generic-amd64.qcow2
- diffos-11-generic-arm64.qcow2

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
