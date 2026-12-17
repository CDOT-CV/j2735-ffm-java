# Contributing to j2735-ffm-java

Thank you for helping improve j2735-ffm-java.  Bug reports, fixes and improvements are all welcome.

## Where to contribute

Please open issues and pull requests in the original repository, **[neaeraconsulting/j2735-ffm-java](https://github.com/neaeraconsulting/j2735-ffm-java)**.  The [USDOT](https://github.com/usdot-jpo-ode/j2735-ffm-java) repository is a fork of it, and the [CDOT](https://github.com/CDOT-CV/j2735-ffm-java) repository is a fork of USDOT's, so changes reach CDOT through USDOT.  A change made in either fork first has to be brought back here to reach everyone.

## Reporting an issue

[Open an issue](https://github.com/neaeraconsulting/j2735-ffm-java/issues) and include:

* The library version, and the groupId you got it from (for example `com.neaeraconsulting`).
* The operating system and architecture (Linux x86_64, Linux aarch64 or Windows x86_64), and the Java version.
* What you were converting: the PDU (for example `MessageFrame` or `Ieee1609Dot2Data`) and the input and output encodings (UPER, OER, XER or JER).
* The error message or log output, and what you expected to happen.
* A sample message that reproduces the problem, if you can share it.  Don't include anything sensitive, such as data that identifies a person or a vehicle.

## Pull requests

1. Fork [neaeraconsulting/j2735-ffm-java](https://github.com/neaeraconsulting/j2735-ffm-java) and create a branch from **`develop`**.
2. Make your change, keeping each pull request to one topic.
3. Add or update tests, and update [README.md](README.md) if the change affects how the library, CLI or demo API is used.
4. Add a line describing the change to [RELEASE-NOTES.md](RELEASE-NOTES.md), under the next version.
5. Open the pull request **into the `develop` branch**.  `main` is only updated from release branches.

The CI runs the unit tests on Linux x86_64, Linux aarch64 and Windows for every pull request.  Please fix any failures before asking for a review.

### Before opening a pull request

Run the unit tests of the library and the demo API (Java 25 is required):

```bash
cd j2735-2024-ffm-lib
./gradlew clean build test
cd ../j2735-2024-api
./gradlew clean build test
```

If you change the C code in `src`, `CMakeLists.txt`, the asn1_codec submodule or the build images:

* Rebuild the native libraries and Java bindings with the Docker build images, and copy the output with `scripts/copy-native-build.sh`, as described in [Rebuilding the libraries and Java bindings](README.md#rebuilding-the-libraries-and-java-bindings).
* Commit the rebuilt libraries, CLIs and bindings with your change.  The builds are reproducible, and the CI checks that the checked-in files are identical to the build output.
* Don't edit the generated Java bindings in `j2735-2024-ffm-lib/src/main/java/generated` by hand: regenerate them instead.

The Windows build needs Windows with Docker Desktop in Windows containers mode.  If you can't run it, say so in the pull request, and the CI output will show whether the Windows files need rebuilding.

## License

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE), the license of this project.
