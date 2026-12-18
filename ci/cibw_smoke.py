"""Run inside cibuildwheel's clean test environment, immediately after wheel install."""
import struct
import sys

from sqlcipher3 import dbapi2 as db


assert sys.version_info[:2] == (3, 13), sys.version
assert struct.calcsize("P") == 8, "expected 64-bit Python"
con = db.connect(":memory:")
# SQLCipher initialises its provider lazily; without a keyed operation the
# cipher_provider_version pragma returns no row (same behaviour as 4.20.0).
con.execute("PRAGMA key = 'synthetic-cibw-smoke-key-only'")
cipher = con.execute("PRAGMA cipher_version").fetchone()[0]
provider = con.execute("PRAGMA cipher_provider_version").fetchone()[0]
sqlite = con.execute("SELECT sqlite_version()").fetchone()[0]
con.close()
print(f"python={sys.version.split()[0]} cipher={cipher!r} sqlite={sqlite!r} provider={provider!r}")
assert cipher == "4.22.0 community", cipher
assert sqlite == "3.55.0", sqlite
assert "OpenSSL 3.5.10" in provider, provider
assert "3.6.0" not in provider, provider
