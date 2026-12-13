#!/bin/sh

# -e: exit on error
# -u: exit on unset variables
set -eu

if [ -f .env ]; then
	. ./.env
elif [ -n "${HOME:-}" ] && \
		[ -f "$HOME/.env" ]; then
	. "$HOME/.env"
fi

email=${EMAIL:-}
workstation=${WORKSTATION:-}
work=${WORK:-}
gitlabhost=${GITLABHOST:-}

if [ -z "$email" ]; then
	usage_error "EMAIL is required"
fi

case "$workstation" in
	true|false) ;;
	*) usage_error "WORKSTATION must be true or false" ;;
esac

case "$work" in
	true|false) ;;
	*) usage_error "WORK must be true or false" ;;
esac

if [ "$work" = "true" ] && [ -z "$gitlabhost" ]; then
	usage_error "GITLABHOST is required when WORK is true"
fi

if [ -n "$gitlabhost" ]; then
	case "$gitlabhost" in
		*[!A-Za-z0-9.-]*) usage_error "GITLABHOST must be a hostname" ;;
	esac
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
