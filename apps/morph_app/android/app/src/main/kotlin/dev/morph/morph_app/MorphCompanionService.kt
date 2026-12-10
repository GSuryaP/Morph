package dev.morph.morph_app

import android.companion.AssociationInfo
import android.companion.CompanionDeviceService
import android.os.Build
import androidx.annotation.RequiresApi

@RequiresApi(Build.VERSION_CODES.S)
class MorphCompanionService : CompanionDeviceService() {

    override fun onDeviceAppeared(associationInfo: AssociationInfo) {
        super.onDeviceAppeared(associationInfo)
        val mac = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            associationInfo.deviceMacAddress?.toString()
        } else {
            null
        }
        val name = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            associationInfo.displayName?.toString()
        } else {
            null
        }
        MorphPresenceBus.emit(
            appeared = true,
            associationId = associationInfo.id,
            displayName = name,
            macAddress = mac,
        )
    }

    override fun onDeviceDisappeared(associationInfo: AssociationInfo) {
        super.onDeviceDisappeared(associationInfo)
        val mac = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            associationInfo.deviceMacAddress?.toString()
        } else {
            null
        }
        val name = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            associationInfo.displayName?.toString()
        } else {
            null
        }
        MorphPresenceBus.emit(
            appeared = false,
            associationId = associationInfo.id,
            displayName = name,
            macAddress = mac,
        )
    }
}

object MorphPresenceBus {
    var listener: ((Map<String, Any?>) -> Unit)? = null

    fun emit(
        appeared: Boolean,
        associationId: Int,
        displayName: String?,
        macAddress: String?,
    ) {
        listener?.invoke(
            mapOf(
                "appeared" to appeared,
                "associationId" to associationId,
                "displayName" to displayName,
                "macAddress" to macAddress,
            ),
        )
    }
}

