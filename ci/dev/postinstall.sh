#!/usr/bin/env bash
set -euo pipefail

# Install dependencies in $1.
install-deps() {
  local args=()
  if [[ ${CI-} ]]; then
    args+=(ci)
  else
    args+=(install)
  fi
  # If there is no package.json then npm will look upward and end up installing
  # from the root resulting in an infinite loop (this can happen if you have not
  # checked out the submodule yet for example). The lib/vscode submodule is not
  # available in every checkout (for example a deploy that does not fetch
  # submodules), so skip it instead of failing; it is only needed when building
  # or running the bundled VS Code, and the server itself does not require it
  # until a request comes in.
  if [[ ! -f "$1/package.json" ]]; then
    if [[ "$1" == lib/vscode ]]; then
      echo "Skipping $1: package.json is missing (submodule not checked out)"
      return 0
    fi
    echo "$1/package.json is missing; did you run git submodule update --init?"
    exit 1
  fi
  pushd "$1"
  echo "Installing dependencies for $PWD"
  npm "${args[@]}"
  popd
}

main() {
  cd "$(dirname "$0")/../.."
  source ./ci/lib.sh

  install-deps test
  install-deps test/e2e/extensions/test-extension
  # We don't need these when running the integration tests
  # so you can pass SKIP_SUBMODULE_DEPS
  if [[ ! ${SKIP_SUBMODULE_DEPS-} ]]; then
    install-deps lib/vscode
  fi
}

main "$@"
