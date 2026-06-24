Telephone is a VoIP SIP softphone for Mac. It allows you to make phone
calls over the Internet or your company network. If your phone line
supports SIP protocol, you can use it on your Mac instead of a
physical phone anywhere you have a decent network connection.

This fork tracks current security patches and adds WebRTC AEC3 echo
cancellation. Build target is **Apple Silicon (arm64) only**.

## Building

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

## Contribution

For the legal reasons, pull requests are not accepted upstream. This
fork is maintained independently.
