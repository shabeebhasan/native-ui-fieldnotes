# Measure Android startup with a Baseline Profile

A fast second launch answers a different question from a cold launch. To find out whether precompilation helps this screen, I want the same entry point, dataset and device in both runs. The only intentional change is the compilation mode.

The benchmark module opens study 11 directly. That detail matters. A recording of someone scrolling a list does not demonstrate a startup improvement.

## Define the path before generating a profile

The test sends an explicit intent to MainActivity with the study number and waits for the Startup journey heading. It then swipes the library to include row creation in the profile.

```kotlin
class ProfileGenerator {
    @get:Rule val rule = BaselineProfileRule()
    @Test fun generate() = rule.collect(packageName = app) {
        library()
        device.swipe(400, 1200, 400, 400, 15)
        device.waitForIdle()
        pressHome()
    }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/benchmark/src/main/java/dev/fieldnotes/benchmark/LibraryBenchmark.kt#L19-L28)

## Run the experiment

Use a physical Android 13 or newer test device, USB debugging and a display tall enough for the sample swipe. Adjust the coordinates for a smaller screen. From the android folder, run the generator separately.

```sh
./gradlew :benchmark:connectedBenchmarkAndroidTest \
  -Pandroid.testInstrumentationRunnerArguments.class=dev.fieldnotes.benchmark.ProfileGenerator
```

Find the generated baseline profile text in the connected test outputs under the benchmark build directory. Copy its contents to `app/src/main/baseline-prof.txt`, rebuild and run the comparison.

```sh
./gradlew :benchmark:connectedBenchmarkAndroidTest \
  -Pandroid.testInstrumentationRunnerArguments.class=dev.fieldnotes.benchmark.StartupComparison
```

The benchmark build uses local debug signing for installation and runs a non-debuggable target. It is intended for measurement only. The comparison requests ten cold starts with CompilationMode.None and ten with Partial using BaselineProfileMode.Require. If the required profile is missing, investigate the packaging instead of silently substituting a different compilation mode.

## Interpret startup carefully

Record device model, OS, power state, build revision and median time to initial display. Keep the raw iteration results and compare the spread. StartupTimingMetric does not tell you whether scrolling got smoother. A frame timing experiment would answer that separately.

No physical-device numbers are reported here. The repository provides the harness and the [profile generation guide](https://developer.android.com/topic/performance/baselineprofiles/create-baselineprofile) explains how Android packages the result.

## Further reading

[Android · baseline-profiles](https://developer.android.com/develop/ui/compose/performance/baseline-profiles)

[Run study 11](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/android-baseline-profile-startup-macrobenchmark/)
