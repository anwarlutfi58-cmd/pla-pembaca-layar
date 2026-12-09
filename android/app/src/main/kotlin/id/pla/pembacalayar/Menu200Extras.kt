package id.pla.pembacalayar

import android.os.Build
import android.view.accessibility.AccessibilityNodeInfo

/** Info tambahan elemen dari menu Info ronde 2 (m200_i_*) dan
 * daftar aksi khusus fokus — dipisahkan dari berkas layanan. */
object Menu200Extras {
    fun extras(
        node: AccessibilityNodeInfo,
        values: Map<String, Any>,
        nodes: List<AccessibilityNodeInfo>,
        showFocusActions: Boolean,
    ): String {
        if (values.isEmpty() && !showFocusActions) {
            return ""
        }
        val parts = mutableListOf<String>()
        fun on(k: String) = Menu200.on(values, k)
        try {
            if (on("m200_i_position") || on("m200_i_count")) {
                val idx = nodes.indexOf(node)
                if (idx >= 0) {
                    if (on("m200_i_position")) parts.add("Item ${idx + 1}")
                    if (on("m200_i_count")) parts.add("dari ${nodes.size}")
                }
            }
            if (on("m200_i_role")) {
                node.className?.toString()?.substringAfterLast(".")
                    ?.takeIf { it.isNotBlank() }?.let { parts.add(it) }
            }
            if (on("m200_i_checked") && node.isCheckable) {
                parts.add(if (node.isChecked) "dicentang" else "tidak dicentang")
            }
            if (on("m200_i_selected")) {
                parts.add(if (node.isSelected) "terpilih" else "tidak terpilih")
            }
            if (on("m200_i_expanded") && Build.VERSION.SDK_INT >= 30) {
                val expanded = try {
                    node.javaClass.getMethod("isExpanded")
                        .invoke(node) as? Boolean ?: false
                } catch (_: Exception) {
                    false
                }
                parts.add(if (expanded) "terbuka" else "tertutup")
            }
            if (on("m200_i_enabled")) {
                parts.add(if (node.isEnabled) "aktif" else "nonaktif")
            }
            if (on("m200_i_focused") && node.isFocused) {
                parts.add("fokus masukan")
            }
            if (on("m200_i_clickable") && node.isClickable) {
                parts.add("bisa diklik")
            }
            if (on("m200_i_longclick") && node.isLongClickable) {
                parts.add("bisa ditekan lama")
            }
            if (on("m200_i_scrollable") && node.isScrollable) {
                parts.add("bisa digulir")
            }
            if (on("m200_i_editable") && node.isEditable) {
                parts.add("bisa ditulis")
            }
            if (on("m200_i_password") && node.isPassword) {
                parts.add("kolom sandi")
            }
            if (on("m200_i_headinglevel") &&
                Build.VERSION.SDK_INT >= 28 && node.isHeading
            ) {
                parts.add("judul")
            }
            if (on("m200_i_collection")) {
                node.collectionItemInfo?.let {
                    parts.add("baris ${it.rowIndex + 1} kolom ${it.columnIndex + 1}")
                }
            } else {
                if (on("m200_i_row")) {
                    node.collectionItemInfo?.let {
                        parts.add("baris ${it.rowIndex + 1}")
                    }
                }
                if (on("m200_i_column")) {
                    node.collectionItemInfo?.let {
                        parts.add("kolom ${it.columnIndex + 1}")
                    }
                }
            }
            if (on("m200_i_hint")) {
                node.hintText?.toString()?.takeIf { it.isNotBlank() }
                    ?.let { parts.add("petunjuk $it") }
            }
            if (on("m200_i_error")) {
                node.error?.toString()?.takeIf { it.isNotBlank() }
                    ?.let { parts.add("kesalahan $it") }
            }
            if (on("m200_i_viewid")) {
                node.viewIdResourceName?.substringAfterLast("/")
                    ?.takeIf { it.isNotBlank() }?.let { parts.add(it) }
            }
            if (showFocusActions) {
                val labels = node.actionList.mapNotNull { action ->
                    action.label?.toString()?.takeIf { it.isNotBlank() }
                }
                if (labels.isNotEmpty()) {
                    parts.add("aksi: " + labels.joinToString(", "))
                }
            }
        } catch (_: Exception) {
        }
        val kept = parts.filter { it.isNotBlank() }
        return if (kept.isEmpty()) "" else ". " + kept.joinToString(", ") + "."
    }
}
