package com.example.flashlight_control

import android.Manifest
import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** Native Android flashlight plugin backed by Camera2 [CameraManager]. */
class FlashlightControlPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware {

    private var channel: MethodChannel? = null
    private var applicationContext: Context? = null
    private var currentActivity: Activity? = null
    private var cameraManager: CameraManager? = null
    private var activeCameraId: String? = null
    private var isTorchOn: Boolean = false
    private var isTorchCallbackRegistered: Boolean = false
    private var lifecycleCallbacks: Application.ActivityLifecycleCallbacks? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    private val torchCallback = object : CameraManager.TorchCallback() {
        override fun onTorchModeChanged(cameraId: String, enabled: Boolean) {
            if (cameraId == activeCameraId) {
                isTorchOn = enabled
            }
        }

        override fun onTorchModeUnavailable(cameraId: String) {
            if (cameraId == activeCameraId) {
                isTorchOn = false
            }
        }
    }

    override fun onAttachedToEngine(
        flutterPluginBinding: FlutterPlugin.FlutterPluginBinding
    ) {
        applicationContext = flutterPluginBinding.applicationContext
        channel = MethodChannel(
            flutterPluginBinding.binaryMessenger,
            CHANNEL_NAME
        ).also { it.setMethodCallHandler(this) }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            METHOD_TOGGLE -> handleToggle(result)
            METHOD_TURN_OFF -> handleTurnOff(result)
            else -> result.notImplemented()
        }
    }

    private fun handleToggle(result: Result) {
        val context = applicationContext
        if (context == null) {
            result.error(
                ERROR_PLUGIN_NOT_ATTACHED,
                "Flashlight plugin is not attached to an Android context.",
                null
            )
            return
        }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            result.error(
                ERROR_UNSUPPORTED_VERSION,
                "Torch mode requires Android 6.0 (API 23) or higher.",
                null
            )
            return
        }

        if (!context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH)) {
            result.error(
                ERROR_NO_FLASH_HARDWARE,
                "This device does not have camera flash hardware.",
                null
            )
            return
        }

        if (!hasRequiredManifestPermissions(context)) {
            result.error(
                ERROR_PERMISSION_MISSING,
                "CAMERA or FLASHLIGHT permission is missing from AndroidManifest.xml.",
                null
            )
            return
        }

        val manager = getOrCreateCameraManager(context)
        if (manager == null) {
            result.error(
                ERROR_NO_FLASH_HARDWARE,
                "CameraManager service is unavailable on this device.",
                null
            )
            return
        }

        val cameraId = try {
            findFlashCameraId(manager)
        } catch (e: CameraAccessException) {
            result.error(
                ERROR_CAMERA_ACCESS,
                "Unable to query camera hardware: ${e.message}",
                null
            )
            return
        } catch (e: SecurityException) {
            result.error(
                ERROR_PERMISSION_DENIED,
                "Permission denied while accessing camera service: ${e.message}",
                null
            )
            return
        } catch (e: Exception) {
            result.error(
                ERROR_FLASHLIGHT,
                "Failed to inspect camera hardware: ${e.message}",
                null
            )
            return
        }

        if (cameraId == null) {
            result.error(
                ERROR_NO_FLASH_HARDWARE,
                "No camera with an available flash unit was found on this device.",
                null
            )
            return
        }

        activeCameraId = cameraId
        ensureTorchCallbackRegistered(manager)

        val targetState = !isTorchOn
        try {
            manager.setTorchMode(cameraId, targetState)
            isTorchOn = targetState
            result.success(targetState)
        } catch (e: CameraAccessException) {
            result.error(
                ERROR_CAMERA_ACCESS,
                "Could not change flashlight state: ${e.message}",
                null
            )
        } catch (e: SecurityException) {
            result.error(
                ERROR_PERMISSION_DENIED,
                "Camera permission denied while toggling flashlight: ${e.message}",
                null
            )
        } catch (e: IllegalArgumentException) {
            result.error(
                ERROR_NO_FLASH_HARDWARE,
                "Selected camera does not support torch mode: ${e.message}",
                null
            )
        } catch (e: Exception) {
            result.error(
                ERROR_FLASHLIGHT,
                "Unexpected error while toggling flashlight: ${e.message}",
                null
            )
        }
    }

    private fun handleTurnOff(result: Result) {
        turnOffSilently()
        result.success(false)
    }

    private fun hasRequiredManifestPermissions(context: Context): Boolean {
        return try {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.PackageInfoFlags.of(
                        PackageManager.GET_PERMISSIONS.toLong()
                    )
                )
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.GET_PERMISSIONS
                )
            }
            val requested = packageInfo.requestedPermissions ?: return false
            requested.contains(Manifest.permission.CAMERA) ||
                requested.contains(PERMISSION_FLASHLIGHT)
        } catch (_: Exception) {
            false
        }
    }

    private fun getOrCreateCameraManager(context: Context): CameraManager? {
        if (cameraManager == null) {
            cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
        }
        return cameraManager
    }

    private fun findFlashCameraId(manager: CameraManager): String? {
        var fallbackId: String? = null
        for (id in manager.cameraIdList) {
            val characteristics = manager.getCameraCharacteristics(id)
            val hasFlash = characteristics.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            if (!hasFlash) continue

            val lensFacing = characteristics.get(CameraCharacteristics.LENS_FACING)
            if (lensFacing == CameraCharacteristics.LENS_FACING_BACK) {
                return id
            }
            if (fallbackId == null) {
                fallbackId = id
            }
        }
        return fallbackId
    }

    private fun ensureTorchCallbackRegistered(manager: CameraManager) {
        if (isTorchCallbackRegistered) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                manager.registerTorchCallback(torchCallback, mainHandler)
                isTorchCallbackRegistered = true
            } catch (_: Exception) {
                // Keep manual state tracking if callback registration fails.
            }
        }
    }

    private fun unregisterTorchCallback() {
        val manager = cameraManager ?: return
        if (!isTorchCallbackRegistered) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                manager.unregisterTorchCallback(torchCallback)
            } catch (_: Exception) {
                // Ignore cleanup exceptions.
            }
        }
        isTorchCallbackRegistered = false
    }

    private fun turnOffSilently() {
        val manager = cameraManager
        val cameraId = activeCameraId
        if (isTorchOn && manager != null && cameraId != null &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
        ) {
            try {
                manager.setTorchMode(cameraId, false)
            } catch (_: Exception) {
                // Never throw during background/lifecycle cleanup.
            }
        }
        isTorchOn = false
    }

    private fun registerLifecycleCallbacks(activity: Activity) {
        unregisterLifecycleCallbacks()
        val callbacks = object : Application.ActivityLifecycleCallbacks {
            override fun onActivityCreated(a: Activity, savedInstanceState: Bundle?) = Unit
            override fun onActivityStarted(a: Activity) = Unit
            override fun onActivityResumed(a: Activity) = Unit
            override fun onActivityStopped(a: Activity) = Unit
            override fun onActivitySaveInstanceState(a: Activity, outState: Bundle) = Unit

            override fun onActivityPaused(a: Activity) {
                if (a === currentActivity) {
                    turnOffSilently()
                }
            }

            override fun onActivityDestroyed(a: Activity) {
                if (a === currentActivity) {
                    turnOffSilently()
                }
            }
        }
        activity.application.registerActivityLifecycleCallbacks(callbacks)
        lifecycleCallbacks = callbacks
    }

    private fun unregisterLifecycleCallbacks() {
        val callbacks = lifecycleCallbacks ?: return
        currentActivity?.application?.unregisterActivityLifecycleCallbacks(callbacks)
        lifecycleCallbacks = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        currentActivity = binding.activity
        registerLifecycleCallbacks(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        unregisterLifecycleCallbacks()
        currentActivity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        currentActivity = binding.activity
        registerLifecycleCallbacks(binding.activity)
    }

    override fun onDetachedFromActivity() {
        turnOffSilently()
        unregisterLifecycleCallbacks()
        currentActivity = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        turnOffSilently()
        unregisterTorchCallback()
        unregisterLifecycleCallbacks()
        channel?.setMethodCallHandler(null)
        channel = null
        currentActivity = null
        cameraManager = null
        activeCameraId = null
        applicationContext = null
    }

    companion object {
        const val CHANNEL_NAME = "flashlight_control"
        const val METHOD_TOGGLE = "toggle"
        const val METHOD_TURN_OFF = "turnOff"
        const val PERMISSION_FLASHLIGHT = "android.permission.FLASHLIGHT"

        const val ERROR_PLUGIN_NOT_ATTACHED = "PLUGIN_NOT_ATTACHED"
        const val ERROR_UNSUPPORTED_VERSION = "UNSUPPORTED_ANDROID_VERSION"
        const val ERROR_NO_FLASH_HARDWARE = "NO_FLASH_HARDWARE"
        const val ERROR_PERMISSION_MISSING = "PERMISSION_MISSING"
        const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        const val ERROR_CAMERA_ACCESS = "CAMERA_ACCESS_ERROR"
        const val ERROR_FLASHLIGHT = "FLASHLIGHT_ERROR"
    }
}
