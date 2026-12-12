package com.example.flashlight_control

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

internal class FlashlightControlPluginTest {
    @Test
    fun onMethodCall_toggleWithoutContext_reportsPluginNotAttached() {
        val plugin = FlashlightControlPlugin()
        var errorCode: String? = null

        val result = object : MethodChannel.Result {
            override fun success(result: Any?) = Unit
            override fun error(code: String, message: String?, details: Any?) {
                errorCode = code
            }

            override fun notImplemented() = Unit
        }

        plugin.onMethodCall(MethodCall(FlashlightControlPlugin.METHOD_TOGGLE, null), result)

        assertEquals(FlashlightControlPlugin.ERROR_PLUGIN_NOT_ATTACHED, errorCode)
    }

    @Test
    fun onMethodCall_unknownMethod_reportsNotImplemented() {
        val plugin = FlashlightControlPlugin()
        var wasNotImplemented = false

        val result = object : MethodChannel.Result {
            override fun success(result: Any?) = Unit
            override fun error(code: String, message: String?, details: Any?) = Unit
            override fun notImplemented() {
                wasNotImplemented = true
            }
        }

        plugin.onMethodCall(MethodCall("unknownMethod", null), result)

        assertTrue(wasNotImplemented)
    }
}
