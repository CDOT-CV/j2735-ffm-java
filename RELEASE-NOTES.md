# v3.0.0

* Upgrade the Java library, demo API, CI, and container images from JDK 22 to JDK 25. ([#11](https://github.com/neaeraconsulting/j2735-ffm-java/pull/11))
* Regenerate the Foreign Function and Memory API bindings with the JDK 25 version of jextract. ([#11](https://github.com/neaeraconsulting/j2735-ffm-java/pull/11))
* Java 25 is now the minimum supported build and runtime version. ([#11](https://github.com/neaeraconsulting/j2735-ffm-java/pull/11))
* Adds dockerfiles to be able to automatically build the Windows dll, and generate correct jextract wrapper code for Windows. ([#12](https://github.com/neaeraconsulting/j2735-ffm-java/pull/12))
* Adds publishing to Maven Central. ([#9](https://github.com/neaeraconsulting/j2735-ffm-java/pull/9))
  * Releases are published from GitHub releases and snapshots from GitHub pre-releases, using the `maven-central-release` and `maven-central-snapshot` environments. ([#24](https://github.com/neaeraconsulting/j2735-ffm-java/pull/24))
  * Publishing is enabled per repository with the `MAVEN_CENTRAL_PUBLISH` variable, and the groupId is set with the `MAVEN_GROUP_ID` variable, defaulting to `io.github.<owner>`. ([#24](https://github.com/neaeraconsulting/j2735-ffm-java/pull/24))
* Adds Linux ARM64 (aarch64) support, including the native library, the `convert-v2x-arm64` CLI and CI tests. ([#13](https://github.com/neaeraconsulting/j2735-ffm-java/pull/13))
* Adds automatic detection of the native library for the current OS and architecture (`LibraryDetector`). ([#13](https://github.com/neaeraconsulting/j2735-ffm-java/pull/13))
* Adds support for OER (Octet Encoding Rules). ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Adds support for JER (JSON Encoding Rules). ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Adds `GeneralCodec` and `Ieee1609Dot2DataCodec` classes. ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Adds batch convert methods ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Uses asn1_codec submodule version with 1609.2, Windows, and JER support. ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Fix XER/JER decoding of 64-bit INTEGER values (such as IEEE 1609.2 Time64 generationTime) on Windows, where C `long` is 32 bits. ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Adds native cli tools in ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10)):
  * Linux lib/convert-v2x
  * windows lib/convert-v2x.exe
* Critical bug fix ([#19](https://github.com/neaeraconsulting/j2735-ffm-java/pull/19), [#20](https://github.com/neaeraconsulting/j2735-ffm-java/pull/20)):
  * Fix a heap over-read in `convert_bytes` when encoding fails due to casting the error code -1 to `size_t`, which crashed the native code and reported a misleading "truncating output" error through the Java library.
* Performance/speed improvements ([#21](https://github.com/neaeraconsulting/j2735-ffm-java/pull/21)):
  * GeneralCodec: use a buffer pool
  * native library: avoid slow pdu lookup for MessageFrame and Ieee1609Dot2Data
  * native library: avoid creating extra output buffer
* Codecs in one class loader share one native library.  Constructing a codec with a different library path now throws `IllegalStateException`, instead of silently calling the library loaded first. ([#32](https://github.com/neaeraconsulting/j2735-ffm-java/issues/32))
* Adds OER, JER, any-PDU and batch conversion endpoints to the demo API. ([#10](https://github.com/neaeraconsulting/j2735-ffm-java/pull/10))
* Upgrade the demo API to Spring Boot 4.1, merging in [CDOT-CV/j2735-ffm-java#1](https://github.com/CDOT-CV/j2735-ffm-java/pull/1) (Upgrade to Spring Boot 4). ([#23](https://github.com/neaeraconsulting/j2735-ffm-java/pull/23), [#26](https://github.com/neaeraconsulting/j2735-ffm-java/pull/26))
* Upgrade Gradle to 9.9.3 and update build dependencies. ([#26](https://github.com/neaeraconsulting/j2735-ffm-java/pull/26))
* The API container runs as a non-root user. ([#26](https://github.com/neaeraconsulting/j2735-ffm-java/pull/26))
* Patch the API container image for a high-severity glibc vulnerability (CVE-2026-136270). ([#26](https://github.com/neaeraconsulting/j2735-ffm-java/pull/26))
* CI builds the Docker build images (Linux x64, Linux arm64, Windows x64) and the API image on pull requests that change them and before publishing, and checks that the checked-in native binaries and jextract bindings are identical to the build output. ([#28](https://github.com/neaeraconsulting/j2735-ffm-java/pull/28))
* The Windows DLL and `convert-v2x.exe` builds are reproducible: they no longer embed the link time. ([#28](https://github.com/neaeraconsulting/j2735-ffm-java/pull/28))

Maven Central:
[com.neaeraconsulting:j2735-2024-ffm-lib:3.0.0](https://central.sonatype.com/artifact/com.neaeraconsulting/j2735-2024-ffm-lib/3.0.0)

**Full Changelog**: https://github.com/neaeraconsulting/j2735-ffm-java/compare/v2.0.2...neaeraconsulting-3.0.0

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