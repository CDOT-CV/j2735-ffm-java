# v3.0.0

* Upgrade the Java library, demo API, CI, and container images from JDK 22 to JDK 25.
* Regenerate the Foreign Function and Memory API bindings with the JDK 25 version of jextract.
* Java 25 is now the minimum supported build and runtime version.
* Adds dockerfiles to be able to automatically build the Windows dll, and generate correct jextract wrapper code for Windows.
* Adds publishing to Maven Central.
  * Releases are published from GitHub releases and snapshots from GitHub pre-releases, using the `maven-central-release` and `maven-central-snapshot` environments.
  * Publishing is enabled per repository with the `MAVEN_CENTRAL_PUBLISH` variable, and the groupId is set with the `MAVEN_GROUP_ID` variable, defaulting to `io.github.<owner>`.
* Adds support for OER (Octet Encoding Rules).
* Adds support for JER (JSON Encoding Rules).
* Adds `GeneralCodec` and `Ieee1609Dot2DataCodec` classes.
* Adds batch convert methods
* Uses asn1_codec submodule to version with 1609.2, Windows, and JER support.
* Fix XER/JER decoding of 64-bit INTEGER values (such as IEEE 1609.2 Time64 generationTime) on Windows, where C `long` is 32 bits.
* Adds native cli tools in:
  * Linux lib/convert-v2x
  * windows lib/convert-v2x.exe
* Critical bug fix:
  * Fix a heap over-read in `convert_bytes` when encoding fails due to casting the error code -1 to `size_t`, which crashed the native code and reported a misleading "truncating output" error through the Java library.
* Performance/speed improvements:
  * GeneralCodec: use a buffer pool
  * native library: avoid slow pdu lookup for MessageFrame and Ieee1609Dot2Data
  * native library: avoid creating extra output buffer
* Upgrade the demo API to Spring Boot 4.1, merging in [CDOT-CV/j2735-ffm-java#1](https://github.com/CDOT-CV/j2735-ffm-java/pull/1) (Upgrade to Spring Boot 4).
* Upgrade Gradle to 9.9.3 and update build dependencies.
* The API container runs as a non-root user.
* Patch the API container image for a high-severity glibc vulnerability (CVE-2026-136270).
* CI builds the Docker build images (Linux x64, Linux arm64, Windows x64) and the API image on pull requests that change them and before publishing, and checks that the checked-in native binaries and jextract bindings are identical to the build output.
* The Windows DLL and `convert-v2x.exe` builds are reproducible: they no longer embed the link time.

# v2.0.2

Use asn1_codec submodule from usdot repository.

Linux library:
[libasnapplication.so](https://github.com/neaeraconsulting/j2735-ffm-java/blob/v2.0.2/lib/libasnapplication.so)

Windows library:
[asnapplication.dll](https://github.com/neaeraconsulting/j2735-ffm-java/blob/v2.0.2/lib/asnapplication.dll)

**Changelog**: https://github.com/neaeraconsulting/j2735-ffm-java/compare/v2.0.1...v2.0.2

# v2.0.1

Issues fixed in [internal review](https://github.com/neaeraconsulting/j2735-ffm-java/pull/2)

**Changelog**: https://github.com/neaeraconsulting/j2735-ffm-java/compare/v2.0.0...v2.0.1

# v2.0.0

Refactor to use the existing C codec from asn1_codec, with a new C API, and backwards compatible Java API, except JER support is removed as noted below.

Includes a Linux native library and adds a Windows native library.  

Adds unit tests which can be run in Windows or Linux.

Only UPER and XER are supported to match the current version of asn1_codec exactly. JER support is not included.

Adds the ability to specify the location of the native library.

Linux library:
[libasnapplication.so](https://github.com/neaeraconsulting/j2735-ffm-java/blob/v2.0.0/lib/libasnapplication.so)

Windows library:
[asnapplication.dll](https://github.com/neaeraconsulting/j2735-ffm-java/blob/v2.0.0/lib/asnapplication.dll)


**Full Changelog**: https://github.com/neaeraconsulting/j2735-ffm-java/compare/v1.0.5...v2.0.0