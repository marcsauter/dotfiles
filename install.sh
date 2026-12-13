#!/bin/sh

# -e: exit on error
# -u: exit on unset variables
set -eu

usage() {
	printf 'Usage: %s requires EMAIL, WORKSTATION=true|false, and WORK=true|false; set GITLABHOST when WORK=true\n' "$0" >&2
}

usage_error() {
	printf 'Error: %s\n' "$1" >&2
	usage
	exit 2
}

if [ -f .env ]; then
	printf 'Found .env at ./.env; loading it.\n' >&2
	. ./.env
elif [ -n "${HOME:-}" ] && \
		[ -f "$HOME/.env" ]; then
	printf 'Found .env at %s; loading it.\n' "$HOME/.env" >&2
	. "$HOME/.env"
else
	printf 'No .env file found; using the current environment.\n' >&2
fi

email=${EMAIL:-}
workstation=${WORKSTATION:-}
work=${WORK:-}
gitlabhost=${GITLABHOST:-}

errors=

if [ -z "$email" ]; then
	errors="${errors}
- EMAIL is required"
fi

case "$workstation" in
	true|false) ;;
	*) errors="${errors}
- WORKSTATION must be true or false" ;;
esac

case "$work" in
	true|false) ;;
	*) errors="${errors}
- WORK must be true or false" ;;
esac

if [ "$work" = "true" ] && [ -z "$gitlabhost" ]; then
	errors="${errors}
- GITLABHOST is required when WORK is true"
fi

if [ -n "$gitlabhost" ]; then
	case "$gitlabhost" in
		*[!A-Za-z0-9.-]*) errors="${errors}
- GITLABHOST must be a hostname" ;;
	esac
fi

if [ -n "$errors" ]; then
	usage_error "Invalid environment settings:${errors}"
fi

export EMAIL="$email"
export WORKSTATION="$workstation"
export WORK="$work"
export GITLABHOST="$gitlabhost"

if ! chezmoi="$(command -v chezmoi)"; then
	bin_dir="${HOME}/.local/bin"
	chezmoi="${bin_dir}/chezmoi"
	echo "Installing chezmoi to '${chezmoi}'" >&2
	if command -v curl >/dev/null; then
		chezmoi_install_script="$(curl -fsSL https://get.chezmoi.io)"
	elif command -v wget >/dev/null; then
		chezmoi_install_script="$(wget -qO- https://get.chezmoi.io)"
	else
		echo "To install chezmoi, you must have curl or wget installed." >&2
		exit 1
	fi
	sh -c "${chezmoi_install_script}" -- -b "${bin_dir}"
	unset chezmoi_install_script bin_dir
fi

# POSIX way to get script's dir: https://stackoverflow.com/a/29834779/12156188
script_dir="$(cd -P -- "$(dirname -- "$(command -v -- "$0")")" && pwd -P)"

# set -- init --source="${script_dir}"
set -- init --apply --source="${script_dir}"

echo "Running 'chezmoi $*'" >&2
# exec: replace current process with chezmoi
exec "$chezmoi" "$@"
