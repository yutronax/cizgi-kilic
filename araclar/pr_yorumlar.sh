#!/bin/sh
set -eu
YZ_ARACLAR=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
exec sh "$YZ_ARACLAR/pr_yorumlar.sh" "$@"
