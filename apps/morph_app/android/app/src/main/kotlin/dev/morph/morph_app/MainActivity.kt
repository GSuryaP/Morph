package dev.morph.morph_app

import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private lateinit var cdmManager: MorphCdmManager
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        cdmManager = MorphCdmManager(this)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.morph.app/cdm",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getCapabilities" -> result.success(cdmManager.getCapabilities())
                "getAssociations" -> result.success(cdmManager.getAssociations())
                "requestAssociation" -> {
                    val filter = call.argument<String>("deviceNameFilter")
                    cdmManager.requestAssociation(filter, result)
                }
                "disassociate" -> {
                    val id = call.argument<Int>("associationId") ?: -1
                    cdmManager.disassociate(id)
                    result.success(null)
                }
                "startObservingPresence" -> {
                    val id = call.argument<Int>("associationId") ?: -1
                    result.success(cdmManager.startObservingPresence(id))
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.morph.app/cdm_presence",
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                MorphPresenceBus.listener = { payload ->
                    mainHandler.post { events?.success(payload) }
                }
            }

            override fun onCancel(arguments: Any?) {
                MorphPresenceBus.listener = null
            }
        })
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (::cdmManager.isInitialized && cdmManager.handleActivityResult(requestCode, resultCode, data)) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }
}

