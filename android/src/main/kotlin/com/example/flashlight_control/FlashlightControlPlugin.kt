package com.example.flashlight_control

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** FlashlightControlPlugin */
class FlashlightControlPlugin :
    FlutterPlugin,
    FlashlightControlPluginApi {
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        FlashlightControlPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FlashlightControlPluginApi.setUp(binding.binaryMessenger, null)
    }
}
