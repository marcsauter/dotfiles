#!/bin/sh

# -e: exit on error
# -u: exit on unset variables
set -eu

usage() {
	printf 'Usage: %s --email <address> --workstation <true|false> --work <true|false> [--gitlabhost <host>]\n' "$0" >&2
}

usage_error() {
	printf 'Error: %s\n' "$1" >&2
	usage
	exit 2
}

email=
workstation=
work=
gitlabhost=
while [ "$#" -gt 0 ]; do
	case "$1" in
		--email)
			if [ "$#" -lt 2 ] || [ -z "$2" ]; then
				usage_error "--email requires an address"
			fi
			case "$2" in
				--*) usage_error "--email requires an address" ;;
			esac
			if [ -n "$email" ]; then
				usage_error "--email may only be specified once"
			fi
			email=$2
			shift 2
			;;
		--workstation)
			if [ "$#" -lt 2 ] || [ -z "$2" ]; then
				usage_error "--workstation requires true or false"
			fi
			if [ -n "$workstation" ]; then
				usage_error "--workstation may only be specified once"
			fi
			case "$2" in
				true|false) workstation=$2 ;;
				*) usage_error "--workstation must be true or false" ;;
			esac
			shift 2
			;;
		--work)
			if [ "$#" -lt 2 ] || [ -z "$2" ]; then
				usage_error "--work requires true or false"
			fi
			if [ -n "$work" ]; then
				usage_error "--work may only be specified once"
			fi
			case "$2" in
				true|false) work=$2 ;;
				*) usage_error "--work must be true or false" ;;
			esac
			shift 2
			;;
		--gitlabhost)
			if [ "$#" -lt 2 ] || [ -z "$2" ]; then
				usage_error "--gitlabhost requires a host"
			fi
			case "$2" in
				--*) usage_error "--gitlabhost requires a host" ;;
				*[!A-Za-z0-9.-]*) usage_error "--gitlabhost must be a hostname" ;;
			esac
			if [ -n "$gitlabhost" ]; then
				usage_error "--gitlabhost may only be specified once"
			fi
			gitlabhost=$2
			shift 2
			;;
		*)
			usage_error "unknown option: $1"
			;;
	esac
done

if [ -z "$email" ] || [ -z "$workstation" ] || [ -z "$work" ]; then
	usage_error "--email, --workstation, and --work are required"
fi

if [ "$work" = "true" ] && [ -z "$gitlabhost" ]; then
	usage_error "--gitlabhost is required when --work is true"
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
