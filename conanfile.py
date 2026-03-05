from conan import ConanFile


class OpenSSLAllConan(ConanFile):
    settings = "os", "compiler", "build_type", "arch"
    requires = "openssl/3.6.1"

    def configure(self):
        self.options["openssl"].no_zlib = True

        if self.settings.os == "Android":
            self.options["openssl"].shared = True

        if self.settings.os in ("tvOS", "watchOS"):
            self.options["openssl"].no_apps = True
