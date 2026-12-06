#!/bin/bash

set -euo pipefail

REPO_ROOT=$(pwd)

assert_not_exists() {
	if [ -e "$1" ] || [ -L "$1" ]; then
		printf 'Expected path to be absent: %s\n' "$1" >&2
		exit 1
	fi
}

assert_file_contains() {
	local path="$1"
	local needle="$2"

	if ! grep -Fq -- "$needle" "$path"; then
		printf 'Expected %s to contain: %s\n' "$path" "$needle" >&2
		exit 1
	fi
}

assert_file_not_contains() {
	local path="$1"
	local needle="$2"

	if grep -Fq -- "$needle" "$path"; then
		printf 'Expected %s to not contain: %s\n' "$path" "$needle" >&2
		exit 1
	fi
}

main() (
	cd "$REPO_ROOT"

	assert_file_contains "$REPO_ROOT/ghostty-linux/.config/ghostty/config" 'ssh-env,no-ssh-terminfo'
	assert_file_contains "$REPO_ROOT/docs/shell.md" 'TERM=xterm-256color'
	assert_file_not_contains "$REPO_ROOT/docs/shell.md" 'infocmp -x xterm-ghostty'
	assert_not_exists "$REPO_ROOT/xterm-ghostty.terminfo"
)

main "$@"
