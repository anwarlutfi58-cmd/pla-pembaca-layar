package id.pla.pembacalayar

/** Peta gestur bawaan (murni, bisa diuji unit). */
object GestureMap {
    val defaultTheme: Map<String, String> = mapOf(
        "swipe_up" to "nav_prev",
        "swipe_down" to "nav_next",
        "swipe_left" to "item_prev",
        "swipe_right" to "item_next",
        "double_tap" to "click",
        "swipe_left_right" to "scroll_down",
        "swipe_right_left" to "scroll_up",
        "swipe_up_down" to "clear",
        "swipe_down_up" to "click",
        "swipe_left_up" to "dictate",
        "swipe_left_down" to "read_chat",
        "swipe_right_up" to "read_screen",
        "swipe_right_down" to "notifications",
        "swipe_up_left" to "extra_menu",
        "swipe_up_right" to "action_menu",
        "swipe_down_left" to "clipboard_menu",
        "swipe_down_right" to "main_menu",
    )
}
