
#!/usr/bin/env bash
# build.sh
#
# Compute:
# - build the code 
# - create a $TARGET_DIR/compute/app/$APP_NAME directory with the files
# - and a start.sh to start the program
# Docker:
# - build the image
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
cd $SCRIPT_DIR
# Set the settings. For src/app/xxx or src/app/zzz/xxx or BUILD_HOST=bastion 
if [ -f "$SCRIPT_DIR/../../../starter.sh" ]; then
    . "$SCRIPT_DIR/../../../starter.sh" env -silent
    . "$BIN_DIR/build_common.sh"
elif [ -f $HOME/compute/shared_compute.sh ]; then
    . $HOME/compute/shared_compute.sh
else
    echo "ERROR: Could not find project starter.sh or $HOME/compute/shared_compute.sh"
    exit 1
fi

if is_deploy_compute; then
    build_rsync .
else
    docker_build $APP_NAME
    if [ "$TF_VAR_deploy_type" == "kubernetes" ]; then
        k8s_create_db_secret
    fi
fi  