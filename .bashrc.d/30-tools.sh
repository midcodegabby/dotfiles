#!/usr/bin/env bash

# Current machine architecture
readonly HOST_ARCH=$(uname -m)

# Defaults
TOOLCHAIN_DIR=${TOOLCHAIN_DIR:-"${HOME}/.local/opt"}
ARM_NONE_EABI=${ARM_NONE_EABI:-true}
OPENOCD=${OPENOCD:-true}

# Toolchain versions - Keep up to date
[[ -n "${ARM_NONE_EABI}" ]] && ARM_NONE_EABI_VER="15.2"
[[ -n "${OPENOCD}" ]] && OPENOCD_VER="0.12.0-7"

function load_toolchains() {
    case "$ARCH" in
        aarch64)
            [[ "${ARM_NONE_EABI}" == true ]] && export PATH="${TOOLCHAIN_DIR}/arm-gnu-toolchain-${ARM_NONE_EABI_VER}.rel1-aarch64-arm-none-eabi/bin:${PATH}"
            [[ "${OPENOCD}" == true ]] && export PATH="${TOOLCHAIN_DIR}/xpack-openocd-${OPNEOCD_VER}/bin:${PATH}"
            ;;
        x86_64)
            [[ "${ARM_NONE_EABI}" == true ]] && export PATH="${TOOLCHAIN_DIR}/arm-gnu-toolchain-${ARM_NONE_EABI_VER}.rel1-x86_64-arm-none-eabi/bin:${PATH}"
            [[ "${OPENOCD}" == true ]] && export PATH="${TOOLCHAIN_DIR}/xpack-openocd-${OPENOCD_VER}/bin:${PATH}"
            ;;
	*)
	    ;;
    esac

    # Load pyenv if present
    if [[ -d "${HOME}/.pyenv" ]]; then
        export PYENV_ROOT="${HOME}/.pyenv"
        if [[ -d "${PYENV_ROOT}/bin" ]] && [[ ":${PATH}:" != *":${PYENV_ROOT}/bin:"* ]]; then
            export PATH="${PYENV_ROOT}/bin:$PATH"
        fi
        eval "$(pyenv init -)"
    fi

    # Clear env vars
    unset TOOLCHAIN_DIR
    unset ARM_NONE_EABI
    unset OPENOCD

    return
}
