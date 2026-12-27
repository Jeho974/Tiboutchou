#!/bin/bash
set -eo pipefail
shasum -a 256 project.yml
find App Core UI Tests -name '*.xcassets' -prune -print -o -type f -print | LC_ALL=C sort
