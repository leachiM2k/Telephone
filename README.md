Telephone is a VoIP SIP softphone for Mac. It allows you to make phone
calls over the Internet or your company network. If your phone line
supports SIP protocol, you can use it on your Mac instead of a
physical phone anywhere you have a decent network connection.

This is an independently maintained fork. Compared to upstream it:

- tracks current third-party libraries and security patches
  (PJSIP 2.15.1, Opus 1.5.2, LibreSSL 4.3.1);
- enables **WebRTC AEC3** echo cancellation;
- formats telephone numbers for the **German** numbering plan using
  Google's libphonenumber (via the PhoneNumberKit Swift package);
- unlocks the formerly paid "Pro" features (full call history, up to 30
  simultaneous calls, no purchase reminder);
- fixes a crash/hang when placing a call from the destination field on
  recent macOS.

Build target is **Apple Silicon (arm64) only**, deployment target
macOS 13.5.

## Building

The `PhoneNumberKit` dependency is managed by Swift Package Manager and
is resolved automatically by Xcode (or `xcodebuild`) on first build — no
manual step is required. The remaining libraries below are vendored as
prebuilt static libraries under `ThirdParty/` and only need to be rebuilt
when their versions change.

### Opus

Opus codec is optional.

Download:

    $ curl -O https://downloads.xiph.org/releases/opus/opus-1.5.2.tar.gz
    $ tar xzvf opus-1.5.2.tar.gz
    $ cd opus-1.5.2

Build and install:

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/Opus --disable-shared CFLAGS='-arch arm64 -Os -mmacosx-version-min=13.5'
    $ make
    $ make install

### LibreSSL

Download:

    $ curl -O https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-4.3.1.tar.gz
    $ curl -O https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-4.3.1.tar.gz.asc
    $ gpg --verify libressl-4.3.1.tar.gz.asc
    $ tar xzvf libressl-4.3.1.tar.gz
    $ cd libressl-4.3.1

Build and install:

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/LibreSSL --disable-shared CFLAGS='-arch arm64 -Os -mmacosx-version-min=13.5'
    $ make
    $ make install

### PJSIP

Download:

    $ curl -L -o pjproject-2.15.1.tar.gz https://github.com/pjsip/pjproject/archive/refs/tags/2.15.1.tar.gz
    $ tar xzvf pjproject-2.15.1.tar.gz
    $ cd pjproject-2.15.1

Create `pjlib/include/pj/config_site.h`:

    #define PJSIP_DONT_SWITCH_TO_TCP 1
    #define PJSUA_MAX_ACC 32
    #define PJMEDIA_RTP_PT_TELEPHONE_EVENTS 101
    #define PJ_DNS_MAX_IP_IN_A_REC 32
    #define PJ_DNS_SRV_MAX_ADDR 32
    #define PJSIP_MAX_RESOLVED_ADDRESSES 32
    #define PJ_HAS_IPV6 1

Patch:

    $ patch -p0 -i /path/to/Telephone/ThirdParty/PJSIP/patches/sock_qos_darwin.patch
    $ patch -p0 -i /path/to/Telephone/ThirdParty/PJSIP/patches/coreaudio_dev.patch

Build and install (remove `--with-opus` if you don't need Opus; remove
`--enable-libwebrtc-aec3` to fall back to Speex echo cancellation):

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/PJSIP --with-opus=/path/to/Telephone/ThirdParty/Opus --with-ssl=/path/to/Telephone/ThirdParty/LibreSSL --enable-libwebrtc-aec3 --disable-video --disable-libyuv --disable-libwebrtc --host=arm-apple-darwin CFLAGS='-arch arm64 -Os -DNDEBUG -mmacosx-version-min=13.5' CXXFLAGS='-arch arm64 -std=c++17 -Os -DNDEBUG -mmacosx-version-min=13.5'
    $ make dep
    $ make lib
    $ make install


Build Telephone.

## Packaging for distribution

`build-pkg.sh` builds, signs, packages and notarizes a distributable
`.pkg`. It requires a *Developer ID Application* and a *Developer ID
Installer* certificate (different from the *Apple Development* certificate
used for local runs) and stored `notarytool` credentials. Configure it via
environment variables (see the comments at the top of the script):

    $ APP_IDENTITY="Developer ID Application: NAME (TEAMID)" \
      INSTALLER_IDENTITY="Developer ID Installer: NAME (TEAMID)" \
      NOTARY_PROFILE=telephone-notary \
      ./build-pkg.sh

The signed, stapled package is written to `Builds/Telephone.pkg`.

## Contribution

For the legal reasons, pull requests are not accepted upstream. This
fork is maintained independently.
