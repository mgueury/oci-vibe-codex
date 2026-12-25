#!/bin/bash
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
cd "$SCRIPT_DIR" || exit 1

. "$HOME/compute/shared_compute.sh" || exit $?

if [ -d wheelhouse ]; then
    install_python --offline --no-index --find-links "$SCRIPT_DIR/wheelhouse"
else
    install_python
fi
