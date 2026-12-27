package com.tomasrepcik.bookish

import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Test
import org.junit.runner.RunWith
import org.junit.runners.Parameterized
import pl.leancode.patrol.PatrolJUnitRunner

@RunWith(Parameterized::class)
class MainActivityTest(private val dartTestName: String) {
    companion object {
        private val runner
            get() = InstrumentationRegistry.getInstrumentation() as PatrolJUnitRunner

        @JvmStatic
        @Parameterized.Parameters(name = "{0}")
        fun testCases(): Array<out Any> {
            runner.setUp(MainActivity::class.java)
            runner.waitForPatrolAppService()
            return runner.listDartTests()
        }
    }

    @Test
    fun runDartTest() {
        runner.runDartTest(dartTestName)
    }
}
