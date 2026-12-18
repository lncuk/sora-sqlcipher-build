#!/usr/bin/env bash
# Generate the SQLCipher amalgamation from the official tag on an isolated Linux runner.
set -euo pipefail

TAG="v4.22.0"
EXPECTED_COMMIT="9c847bda1c2a24f1fdec634399529253163766fc"
WORK="${RUNNER_TEMP:-/tmp}/sqlcipher-source-${TAG}"
PROJECT="${GITHUB_WORKSPACE:-$PWD}"
STAGING="$PROJECT/staging"
rm -rf "$WORK"
mkdir -p "$STAGING"

git clone --quiet --depth 1 --branch "$TAG" https://github.com/sqlcipher/sqlcipher "$WORK"
ACTUAL_COMMIT="$(git -C "$WORK" rev-parse HEAD)"
if [ "$ACTUAL_COMMIT" != "$EXPECTED_COMMIT" ]; then
  echo "Tag $TAG resolved to $ACTUAL_COMMIT, expected $EXPECTED_COMMIT" >&2
  exit 1
fi

cd "$WORK"
export CFLAGS="-DSQLITE_ENABLE_UPDATE_DELETE_LIMIT -DSQLITE_HAS_CODEC=1 -DSQLITE_TEMP_STORE=2 -O2"
./configure --disable-tcl --fts3 --fts4 --fts5 --update-limit --enable-load-extension --enable-threadsafe
make sqlite3.c sqlite3.h

grep -q 'CIPHER_VERSION_NUMBER 4.22.0' sqlite3.c
grep -Eq 'SQLITE_VERSION[[:space:]]+"3\.55\.0"' sqlite3.c

C_SHA="$(sha256sum sqlite3.c | cut -d' ' -f1)"
H_SHA="$(sha256sum sqlite3.h | cut -d' ' -f1)"
cat > "$STAGING/SQLCIPHER_VERSION" <<EOF
tag=$TAG
commit=$ACTUAL_COMMIT
source=https://github.com/sqlcipher/sqlcipher
sqlite3.c.sha256=$C_SHA
sqlite3.h.sha256=$H_SHA
EOF
cp sqlite3.c sqlite3.h "$STAGING/"
cp "$STAGING/SQLCIPHER_VERSION" "$PROJECT/vendor/SQLCIPHER_VERSION"
echo "Generated SQLCipher $TAG at $ACTUAL_COMMIT"
echo "sqlite3.c sha256=$C_SHA"
echo "sqlite3.h sha256=$H_SHA"
