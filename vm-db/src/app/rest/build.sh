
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
cd "$SCRIPT_DIR" || exit 1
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
    build_rsync . || exit $?
    if [[ "${LIVELABS:-}" == true && -z "${IS_BASTION:-}" ]]; then
        (
            # Match the Compute runtime, even when building on a different architecture.
            wheel_arch=x86_64
            if [ "${TF_VAR_instance_shape:-}" = VM.Standard.A1.Flex ]; then
                wheel_arch=aarch64
            fi
            platforms=(--platform "manylinux2014_$wheel_arch")
            for minor in {34..17}; do
                platforms+=(--platform "manylinux_2_${minor}_$wheel_arch")
            done

            pip_python=python3.12
            if ! "$pip_python" -m pip --version >/dev/null 2>&1; then
                pip_python=python3
            fi
            app_dir="$TARGET_DIR/compute/app/$APP_DIR"
            download_dir=$(mktemp -d "$app_dir/.wheelhouse.XXXXXX") || exit 1
            trap 'rm -rf -- "$download_dir"' EXIT

            echo "Downloading REST wheels for Linux $wheel_arch and Python 3.12"
            "$pip_python" -m pip download --only-binary=:all: \
                --implementation cp --python-version 3.12 --abi cp312 "${platforms[@]}" \
                -r requirements.txt -d "$download_dir" || exit $?
            rm -rf -- "$app_dir/wheelhouse" &&
                mv -- "$download_dir" "$app_dir/wheelhouse"
        ) || exit $?
    fi
else
    docker_build $APP_NAME
    if [ "$TF_VAR_deploy_type" == "kubernetes" ]; then
        k8s_create_db_secret
    fi
fi
