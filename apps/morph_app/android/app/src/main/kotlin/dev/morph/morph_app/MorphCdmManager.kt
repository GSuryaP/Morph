package dev.morph.morph_app

import android.app.Activity
import android.companion.AssociationInfo
import android.companion.AssociationRequest
import android.companion.BluetoothDeviceFilter
import android.companion.CompanionDeviceManager
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.MethodChannel
import java.util.regex.Pattern

class MorphCdmManager(private val activity: Activity) {

    companion object {
        const val REQUEST_SELECT_DEVICE = 4101
    }

    private var pendingAssociationResult: MethodChannel.Result? = null

    private val cdm: CompanionDeviceManager?
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            activity.getSystemService(Context.COMPANION_DEVICE_SERVICE) as? CompanionDeviceManager
        } else {
            null
        }

    fun getCapabilities(): Map<String, Any> {
        val hasFeature = activity.packageManager.hasSystemFeature(
            PackageManager.FEATURE_COMPANION_DEVICE_SETUP,
        )
        val supported = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && hasFeature && cdm != null
        return mapOf(
            "supportsCdm" to supported,
            "sdkInt" to Build.VERSION.SDK_INT,
            "notes" to if (supported) {
                "Android CDM available (API ${Build.VERSION.SDK_INT})."
            } else {
                "CDM unavailable on this device/API level."
            },
        )
    }

    fun getAssociations(): List<Map<String, Any?>> {
        val manager = cdm ?: return emptyList()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return manager.myAssociations.map { info ->
                mapOf(
                    "id" to info.id,
                    "displayName" to (info.displayName?.toString() ?: "Companion Device"),
                    "macAddress" to info.deviceMacAddress?.toString(),
                    "deviceProfile" to info.deviceProfile,
                )
            }
        }
        @Suppress("DEPRECATION")
        return manager.associations.mapIndexed { idx, mac ->
            mapOf(
                "id" to idx,
                "displayName" to mac,
                "macAddress" to mac,
                "deviceProfile" to null,
            )
        }
    }

    fun requestAssociation(deviceNameFilter: String?, result: MethodChannel.Result) {
        val manager = cdm
        if (manager == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.success(null)
            return
        }
        pendingAssociationResult = result

        val filterBuilder = BluetoothDeviceFilter.Builder()
        if (!deviceNameFilter.isNullOrBlank()) {
            filterBuilder.setNamePattern(Pattern.compile(".*${Pattern.quote(deviceNameFilter)}.*"))
        }

        val request = AssociationRequest.Builder()
            .addDeviceFilter(filterBuilder.build())
            .setSingleDevice(false)
            .build()

        val callback = object : CompanionDeviceManager.Callback() {
            override fun onAssociationPending(intentSender: IntentSender) {
                activity.startIntentSenderForResult(
                    intentSender,
                    REQUEST_SELECT_DEVICE,
                    null,
                    0,
                    0,
                    0,
                )
            }

            override fun onAssociationCreated(associationInfo: AssociationInfo) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pendingAssociationResult?.success(
                        mapOf(
                            "id" to associationInfo.id,
                            "displayName" to (associationInfo.displayName?.toString() ?: "Companion"),
                            "macAddress" to associationInfo.deviceMacAddress?.toString(),
                            "deviceProfile" to associationInfo.deviceProfile,
                        ),
                    )
                    pendingAssociationResult = null
                }
            }

            override fun onFailure(error: CharSequence?) {
                pendingAssociationResult?.error("CDM_ERROR", error?.toString(), null)
                pendingAssociationResult = null
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.associate(request, activity.mainExecutor, callback)
        } else {
            @Suppress("DEPRECATION")
            manager.associate(request, callback, null)
        }
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_SELECT_DEVICE) return false
        val pending = pendingAssociationResult ?: return true
        pendingAssociationResult = null

        if (resultCode != Activity.RESULT_OK || data == null) {
            pending.success(null)
            return true
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val info = data.getParcelableExtra(
                CompanionDeviceManager.EXTRA_ASSOCIATION,
                AssociationInfo::class.java,
            )
            if (info != null) {
                pending.success(
                    mapOf(
                        "id" to info.id,
                        "displayName" to (info.displayName?.toString() ?: "Companion"),
                        "macAddress" to info.deviceMacAddress?.toString(),
                        "deviceProfile" to info.deviceProfile,
                    ),
                )
                return true
            }
        }

        pending.success(
            mapOf(
                "id" to 0,
                "displayName" to "Associated Bluetooth Device",
                "macAddress" to null,
            ),
        )
        return true
    }

    fun disassociate(associationId: Int) {
        val manager = cdm ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.disassociate(associationId)
        }
    }

    fun startObservingPresence(associationId: Int): Boolean {
        val manager = cdm ?: return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val info = manager.myAssociations.firstOrNull { it.id == associationId } ?: return false
            val mac = info.deviceMacAddress ?: return false
            manager.startObservingDevicePresence(mac.toString())
            return true
        }
        return false
    }
}

