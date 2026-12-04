# shellcheck shell=bash
#
# Sourced by install-codespace-tools, sync-codespace-plugins, and script/test.
#
# Return 0 (true) only if a tool is installed AND actually usable. `probe`
# is a version flag the binary must run successfully (e.g. --version, -V),
# which also catches a binary that's present but broken at runtime — e.g.
# linked against a newer glibc than the system provides ("version
# `GLIBC_2.xx' not found"), which `command -v` alone can't detect. Pass
# "none" for tools with no version flag (checked by presence only). A missing
# *weak* glibc version only prints a warning and exits 0, but the binary can
# still crash later, so that warning also counts as not ready.
tool_ready() {
  local cmd=$1 probe=$2 out
  command -v "$cmd" >/dev/null 2>&1 || return 1
  if [ "$probe" = none ]; then
    return 0
  fi
  out=$("$cmd" "$probe" </dev/null 2>&1) || return 1
  case $out in *GLIBC_*"not found"*) return 1 ;; esac
}
