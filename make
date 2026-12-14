#!/bin/sh
export PACKAGES="-wpad-basic-mbedtls wpad-mbedtls"
exec /usr/bin/make "$@"
