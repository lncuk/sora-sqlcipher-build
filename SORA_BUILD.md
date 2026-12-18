# Sora isolated SQLCipher build

This public repository is an isolated build recipe. It starts from the official
`sqlcipher3` 0.6.5 source distribution and changes only:

* `conanfile.py`: OpenSSL is pinned to `openssl/3.5.10`, ConanCenter recipe
  revision `da9860195189fb3a5812dc3243ec7869`;
* the package version gets the local suffix `+sora.4220.ossl3510` so the binary
  cannot be confused with the official PyPI wheel;
* `.github/workflows/build.yml` regenerates the SQLCipher 4.22.0 amalgamation
  from official tag `v4.22.0` (commit
  `9c847bda1c2a24f1fdec634399529253163766fc`) on Ubuntu, installs that
  generated source into this tree on the Windows runner, then builds and
  smoke-tests one CPython 3.13 x64 wheel on GitHub-hosted runners.

The repository contains only public sources, public metadata, our build recipe
and a synthetic smoke test. Build outputs are CI artifacts, not PyPI releases.
No private application files, databases, keys, profiles, configuration or
personal data are stored or uploaded here.

The upstream driver is licensed under the zlib-style terms in `LICENSE`.
SQLCipher/SQLite and OpenSSL retain their own licenses.
