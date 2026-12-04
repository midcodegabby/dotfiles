#!/usr/bin/env bash

# Create symlinks between $HOME/.* and the versions in this repo

readonly SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)

readonly CURRENT_GIT_DIR=$(git rev-parse --show-toplevel)
readonly PARENT_GIT_DIR=$(git rev-parse --show-superproject-working-tree)

readonly DOTFILE_SEARCH_DIR=${PARENT_GIT_DIR:-"${CURRENT_GIT_DIR}"}

if [[ "${DOTFILE_SEARCH_DIR}" == "${CURRENT_GIT_DIR}" ]]; then
    readonly GIT_SUBMODULE_DIR=""
else
    readonly GIT_SUBMODULE_DIR="[^/]*/"
fi

# Nice colors for linking messages
readonly GREEN='\033[0;32m'
readonly BYELLOW='\033[1;33m'
readonly NO_COLOR='\033[0m'

VERBOSE=true
FORCE=false

# Check if XDG_CONFIG_HOME is set
if [[ ! -z $XDG_CONFIG_HOME ]]; then
    XDG_CONFIG_HOME="${HOME}/.config"
fi

################################################################################
## create_symlink
################################################################################
create_symlink() {
    local -r file_path="$1"
    local -r link_path="$2"

    ln -sf "${file_path}" "${link_path}"
    printf "${GREEN}%s${NO_COLOR} -> %s\n" "${link_path}" "${file_path}"
    return 0
}

################################################################################
## check_and_create_symlink
################################################################################
check_and_create_symlink() {
    local -r file_path="$1"
    local -r link_path="$2"

    local -r link_path_links_to="$(readlink -f ${link_path})"

    # Check if parent dir of link_path does not exist
    if [[ ! -d "${link_path%/*}" ]]; then
        # Create folder and symlink
        mkdir -p "${link_path%/*}"
        create_symlink "${file_path}" "${link_path}"
        return 0
    fi

    # Check if link_path does not exist
    if [[ ! -f "${link_path}" ]]; then
        create_symlink "${file_path}" "${link_path}"
        return 0
    fi

    # Check if link_path already links to file_path
    if [[ ${link_path_links_to} == "${file_path}" ]]; then
        [[ $VERBOSE == true ]] && echo -e "${link_path} already links to ${file_path}"
        return 1
    fi

    if [[ "${FORCE}" == true ]]; then
        create_symlink "${file_path}" "${link_path}"
        return 0
    else
        printf "${BYELLOW}WARNING:${NO_COLOR}%s already links to a different file %s:\n\tUse [-f] to overwrite this link with %s\n" "${link_path}" "${link_path_links_to}" "${file_path}"
        return 1
    fi
}

################################################################################
## parse_dotfiles
################################################################################
parse_dotfiles() {
    local dotfiles=( $(find "${DOTFILE_SEARCH_DIR}" -path '*/.git*' -prune -o \
        ! -name "README.md" \
        ! -name "${BASH_SOURCE[0]##*/}" \
        ! -name "README.md" \
        ! -name "LICENSE" \
        ! -name "*.swp" \
        -type f -print) )

    # Sort the dotfiles such that the dotfiles in this submodule are first
    readarray -t dotfiles < <(printf '%s\n' "${dotfiles[@]}" | \
        awk -v sort_first="${CURRENT_GIT_DIR}" -F'\n' '
            { ($1 ~ sort_first) ? val=0 : val=1 } { print val "\t" $1 }' | \
        sort -t$'\t' -k1,1n | \
        cut -d$'\t' -f2)

    # Loop over all dotfiles in this repo
    for dotfile in "${dotfiles[@]}"; do
        relative_link_path="${HOME}/$(echo ${dotfile} | sed 's|'"${DOTFILE_SEARCH_DIR}/${GIT_SUBMODULE_DIR}"'||g')"
        check_and_create_symlink ${dotfile} ${relative_link_path}
    done

    return 0
}

while getopts "vfh" opt; do
    case $opt in
        v)
            VERBOSE=true
            ;;
        f)
            FORCE=true
            ;;
        ?|h)
            echo "Usage: "${BASH_SOURCE[0]}" [-v] [-f]"
            echo "  -v: verbose output"
            echo "  -f: force"
            exit 1
            ;;
    esac
done

parse_dotfiles

# Ensure that default shell is bash
if [[ "$(ps -p ${PPID} -o comm=)" == "sh" ]]; then
    chsh -s /bin/bash
fi
