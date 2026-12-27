package dev.fieldnotes.benchmark

import android.content.Intent
import androidx.benchmark.macro.*
import androidx.benchmark.macro.junit4.BaselineProfileRule
import androidx.benchmark.macro.junit4.MacrobenchmarkRule
import androidx.test.uiautomator.By
import androidx.test.uiautomator.Until
import org.junit.Rule
import org.junit.Test

private const val app = "dev.fieldnotes"
private fun MacrobenchmarkScope.library() {
    startActivityAndWait(Intent(Intent.ACTION_MAIN).setClassName(app, "$app.MainActivity")
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK).putExtra("lab", 11))
    check(device.wait(Until.hasObject(By.text("Startup journey")), 10000))
}

class ProfileGenerator {
    @get:Rule val rule = BaselineProfileRule()
    @Test fun generate() = rule.collect(packageName = app) {
        library()
        device.swipe(400, 1200, 400, 400, 15)
        device.waitForIdle()
        pressHome()
    }
}

class StartupComparison {
    @get:Rule val rule = MacrobenchmarkRule()
    @Test fun noProfile() = runMode(CompilationMode.None())
    @Test fun withProfile() = runMode(CompilationMode.Partial(baselineProfileMode = BaselineProfileMode.Require))
    private fun runMode(mode: CompilationMode) = rule.measureRepeated(
        packageName = app, metrics = listOf(StartupTimingMetric()), compilationMode = mode,
        startupMode = StartupMode.COLD, iterations = 10, setupBlock = { pressHome() }
    ) { library() }
}
