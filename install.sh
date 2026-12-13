#!/bin/sh

# -e: exit on error
# -u: exit on unset variables
# -a: automatically export all variables
set -eua

if [ -f .env ]; then
	printf 'found .env at ./.env; loading it.\n' >&2
	. ./.env
elif [ -n "${HOME:-}" ] && \
		[ -f "$HOME/.env" ]; then
	printf 'found .env at %s; loading it.\n' "$HOME/.env" >&2
	. "$HOME/.env"
else
	printf 'no .env file found; using the current environment.\n' >&2
fi

set +a # stop automatically exporting all variables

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
