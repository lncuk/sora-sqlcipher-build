from conan import ConanFile

class OpensslRecipe(ConanFile):
    def requirements(self):
        # Sora build: supported OpenSSL 3.5 LTS patch line, pinned recipe revision.
        self.requires('openssl/3.5.10#da9860195189fb3a5812dc3243ec7869')
