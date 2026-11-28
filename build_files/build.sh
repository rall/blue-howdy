#!/bin/bash
set -uexo pipefail

dnf5 -y --refresh copr enable starfish/howdy-beta
dnf5 -y install howdy howdy-gtk
dnf5 -y copr disable starfish/howdy-beta
