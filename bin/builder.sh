#!/bin/bash

set -e

VERSION=${1}

CODENAME=$(awk -F= '$1 == "VERSION_CODENAME" { gsub(/"/, "", $2); print $2 }' /etc/os-release)

NAME=python
ARCH=$(uname -p)
BUILD_ARGS=

if [[ "${DEBUG}" == "true" ]]; then
  BUILD_ARGS="-v"
fi

SEMVER_REGEX="^(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*))?(\.(0|[1-9][0-9]*))?([a-z-].*)?$"

function check_semver () {
  if [[ ! "${1}" =~ ${SEMVER_REGEX} ]]; then
    echo "Not a semver like version - aborting: ${1}" >&2
    exit 1
  fi
  export MAJOR=${BASH_REMATCH[1]}
  export MINOR=${BASH_REMATCH[3]}
  export PATCH=${BASH_REMATCH[5]}
}

if [[ ! -f "/usr/local/share/python-build/${VERSION}" ]]; then
  echo "Missing build definition for ${VERSION}. Trying to find older patch build definition"
  check_semver "${VERSION}"
  if [[ ! "${MAJOR}" || ! "${MINOR}" || ! "${PATCH}" ]]; then
    echo "Invalid version: ${TOOL_VERSION}" >&2
    exit 1
  fi
  oldVersion=$(find /usr/local/share/python-build -type f -name "${MAJOR}.${MINOR}.*" -printf '%f\n' | grep -P '^\d+\.\d+.\d+$' | sort --version-sort -r | head -n 1)

  if [[ -z $oldVersion ]]; then
    echo "No usable definition found" >&2
    exit 1
  fi

  echo "Using version $oldVersion"

  cp "/usr/local/share/python-build/$oldVersion" "/usr/local/share/python-build/${VERSION}"
  sed -i "s/Python-${oldVersion}/Python-${VERSION}/g" "/usr/local/share/python-build/${VERSION}"
  sed -i "s#python/${oldVersion}#python/${VERSION}#g" "/usr/local/share/python-build/${VERSION}"
  sed -i -E 's/#[a-z0-9]+"/"/' "/usr/local/share/python-build/${VERSION}"
fi

PREFIX="/usr/local/${NAME}/${VERSION}"

# no static libpython and no C test modules, python-build keeps `--enable-shared`
export PYTHON_CONFIGURE_OPTS="--without-static-libpython --disable-test-modules"

echo "Building ${NAME} ${VERSION} for ${CODENAME}-${ARCH}"
python-build ${BUILD_ARGS} "${VERSION}" "${PREFIX}"

# not needed at runtime, like the official python images: the test suites, and
# the tkinter based modules with the idle launchers, `_tkinter` isn't built.
# Keep them when the builder ever installs `tk-dev`.
echo "Removing unused files from ${NAME} ${VERSION}"
find "${PREFIX}/lib" -depth -type d \( -name test -o -name tests -o -name idle_test \) -exec rm -rf '{}' +
find "${PREFIX}/lib" -mindepth 2 -maxdepth 2 -type d \( -name idlelib -o -name tkinter -o -name turtledemo \) -exec rm -rf '{}' +
find "${PREFIX}/bin" -name 'idle*' -delete

echo "Stripping debug symbols from ${NAME} ${VERSION}"
find "${PREFIX}" -type f \( -name '*.so' -o -name '*.so.*' \) -exec strip --strip-unneeded '{}' +
find "${PREFIX}/bin" -type f -name 'python*' ! -name '*-config' ! -name '*.py' -exec strip --strip-unneeded '{}' +

"/usr/local/${NAME}/${VERSION}/bin/python" -v

echo "Compressing ${NAME} ${VERSION} for ${CODENAME}-${ARCH}"
tar -cJf "/cache/${NAME}-${VERSION}-${CODENAME}-${ARCH}.tar.xz" -C /usr/local/${NAME} "${VERSION}"
