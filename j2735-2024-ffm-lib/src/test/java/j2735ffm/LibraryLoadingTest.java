/*
   Copyright 2026 Neaera Consulting LLC

   Licensed under the Apache License, Version 2.0 (the "License");
   you may not use this file except in compliance with the License.
   You may obtain a copy of the License at

       http://www.apache.org/licenses/LICENSE-2.0

   Unless required by applicable law or agreed to in writing, software
   distributed under the License is distributed on an "AS IS" BASIS,
   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   See the License for the specific language governing permissions and
   limitations under the License.
*/
package j2735ffm;

import static java.nio.file.StandardCopyOption.REPLACE_EXISTING;
import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.not;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.io.IOException;
import java.lang.foreign.Arena;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.reflect.InvocationTargetException;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/**
 * Tests that a class loader binds to one native library.  The binding is static and can't
 * be reset, and the other test classes load the library in the same JVM, so each test loads
 * fresh copies of the library's classes in its own class loader and calls them by reflection.
 */
class LibraryLoadingTest extends BaseCodecTest {

  private static final String VEHICLE_EVENT_FLAGS_PDU = "VehicleEventFlags";
  private static final String VEHICLE_EVENT_FLAGS_UPER = "8740FE";
  private static final String VEHICLE_EVENT_FLAGS_XER =
      "<VehicleEventFlags>10000001111111</VehicleEventFlags>";

  private static final URL MAIN_CLASSES =
      GeneralCodec.class.getProtectionDomain().getCodeSource().getLocation();

  // The library the other tests use, and an identical copy of it at another path
  private static Path original;
  private static Path copy;

  private IsolatedLoader loader;

  @BeforeAll
  static void copyLibrary() throws IOException {
    original = getLibPath().toRealPath();
    // Not a @TempDir: a test loads the copy, and Windows can't delete a loaded DLL before
    // the JVM exits.  The next run overwrites it.
    Path dir = Files.createDirectories(Path.of("build", "tmp", "library-loading-test"));
    copy = Files.copy(original, dir.resolve(original.getFileName()), REPLACE_EXISTING)
        .toRealPath();
  }

  @BeforeEach
  void newLoader() {
    loader = new IsolatedLoader();
  }

  @AfterEach
  void closeLoader() throws IOException {
    loader.close();
  }

  @Test
  void sameLibrary_generalThenMessageFrame_bothConvert() throws Throwable {
    Object general = newCodec("GeneralCodec", original);
    Object messageFrame = newCodec("MessageFrameCodec", original);
    Object general2 = newCodec("GeneralCodec", original);
    assertConverts(general);
    assertConverts(messageFrame);
    assertConverts(general2);
  }

  @Test
  void sameLibrary_messageFrameThenGeneral_bothConvert() throws Throwable {
    Object messageFrame = newCodec("MessageFrameCodec", original);
    Object general = newCodec("GeneralCodec", original);
    assertConverts(messageFrame);
    assertConverts(general);
  }

  @Test
  void sameLibrary_equivalentPath_reused() throws Throwable {
    Path dir = original.getParent();
    Path name = original.getFileName();
    Object first = newCodec("GeneralCodec", original);
    Object dotPath = newCodec("GeneralCodec", dir.resolve(".").resolve(name));
    Object dotDotPath = newCodec("GeneralCodec",
        dir.resolve("..").resolve(dir.getFileName()).resolve(name));
    assertConverts(first);
    assertConverts(dotPath);
    assertConverts(dotDotPath);
  }

  @Test
  void differentLibrary_originalFirst_rejectedNamingBothPaths() throws Throwable {
    newCodec("GeneralCodec", original);
    IllegalStateException ex = assertThrows(IllegalStateException.class,
        () -> newCodec("MessageFrameCodec", copy));
    assertThat(ex.getMessage(), containsString(original.toString()));
    assertThat(ex.getMessage(), containsString(copy.toString()));
  }

  @Test
  void differentLibrary_copyFirst_rejectedNamingBothPaths() throws Throwable {
    newCodec("MessageFrameCodec", copy);
    IllegalStateException ex = assertThrows(IllegalStateException.class,
        () -> newCodec("GeneralCodec", original));
    assertThat(ex.getMessage(), containsString(copy.toString()));
    assertThat(ex.getMessage(), containsString(original.toString()));
  }

  @Test
  void afterRejection_firstCodecStillWorks() throws Throwable {
    Object first = newCodec("GeneralCodec", copy);
    assertThrows(IllegalStateException.class, () -> newCodec("GeneralCodec", original));
    assertConverts(first);

    // The downcall handle is still bound to the first library, which is a separate module
    // from the rejected one even though the files are identical
    Class<?> convertH = Class.forName(
        "generated." + (isWindows() ? "windows" : "linux") + ".convert_h", true, loader);
    long active = ((MemorySegment) convertH.getMethod("convert_bytes$address").invoke(null))
        .address();
    try (Arena arena = Arena.ofConfined()) {
      long copyAddress = SymbolLookup.libraryLookup(copy, arena)
          .findOrThrow("convert_bytes").address();
      long originalAddress = SymbolLookup.libraryLookup(original, arena)
          .findOrThrow("convert_bytes").address();
      assertThat(active, equalTo(copyAddress));
      assertThat(active, not(equalTo(originalAddress)));
    }
  }

  private Object newCodec(String className, Path libraryPath) throws Throwable {
    Class<?> codecClass = Class.forName("j2735ffm." + className, true, loader);
    try {
      return codecClass.getConstructor(long.class, long.class, long.class, Path.class)
          .newInstance(TEXT_BUFFER_SIZE, BINARY_BUFFER_SIZE, ERROR_BUFFER_SIZE, libraryPath);
    } catch (InvocationTargetException e) {
      throw e.getCause();
    }
  }

  private static void assertConverts(Object codec) throws ReflectiveOperationException {
    String xer = (String) codec.getClass()
        .getMethod("uperToXer", String.class, byte[].class)
        .invoke(codec, VEHICLE_EVENT_FLAGS_PDU, hexFormat.parseHex(VEHICLE_EVENT_FLAGS_UPER));
    assertThat(xer, equalTo(VEHICLE_EVENT_FLAGS_XER));
  }

  /**
   * Defines its own copies of the library's classes, from the main classes directory, and
   * delegates everything else, such as the test classes and slf4j, to the test class loader.
   */
  private static final class IsolatedLoader extends URLClassLoader {

    IsolatedLoader() {
      super(new URL[] {MAIN_CLASSES}, LibraryLoadingTest.class.getClassLoader());
    }

    @Override
    protected Class<?> loadClass(String name, boolean resolve) throws ClassNotFoundException {
      if (!name.startsWith("j2735ffm.") && !name.startsWith("generated.")) {
        return super.loadClass(name, resolve);
      }
      synchronized (getClassLoadingLock(name)) {
        Class<?> loaded = findLoadedClass(name);
        if (loaded == null) {
          try {
            loaded = findClass(name);
          } catch (ClassNotFoundException e) {
            // A test class in the same package
            return super.loadClass(name, resolve);
          }
        }
        if (resolve) {
          resolveClass(loaded);
        }
        return loaded;
      }
    }
  }
}
