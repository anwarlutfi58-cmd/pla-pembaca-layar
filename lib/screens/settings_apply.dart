import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';

/// Simpan pengaturan dan kirim semuanya ke layanan native lewat
/// MethodChannel, supaya suara yang dipakai layanan selalu sama dengan
/// yang dipilih di layar Pengaturan. Bila layanan belum berjalan,
/// pengaturan tetap tersimpan dan dipakai saat layanan dinyalakan.
Future<void> applySettings(ReaderSettings settings) async {
  await settings.save();
  try {
    await ReaderChannel.setRate(settings.rate);
    await ReaderChannel.setPitch(settings.pitch);
    await ReaderChannel.setVolume(settings.volume);
    await ReaderChannel.setLanguage(settings.language);
    await ReaderChannel.setGranularity(settings.granularity);
    await ReaderChannel.setVerbosity(settings.verbosity);
    await ReaderChannel.setEarcons(settings.earcons);
    await ReaderChannel.setInvertGestures(settings.invertGestures);
    await ReaderChannel.setAutoReadNotifications(
      settings.autoReadNotifications,
    );
    await ReaderChannel.setNotificationVoice(settings.notificationVoice);
    await ReaderChannel.setSecondaryLanguage(settings.secondaryLanguage);
    await ReaderChannel.setNotificationTtsEngine(
      settings.notificationTtsEngine,
    );
    await ReaderChannel.setSingleTtsEngine(settings.singleTtsEngine);
    await ReaderChannel.setDuckAudio(settings.duckAudio);
    await ReaderChannel.setAccessibilityVolume(
      settings.accessibilityVolume,
    );
    await ReaderChannel.setProximitySensor(settings.proximitySensor);
    await ReaderChannel.setTouchToStop(settings.touchToStop);
    await ReaderChannel.setEmojiMode(settings.emojiMode);
    await ReaderChannel.setReadCustomLabels(settings.readCustomLabels);
    await ReaderChannel.setReadListItems(settings.readListItems);
    await ReaderChannel.setReadHints(settings.readHints);
    await ReaderChannel.setSoundTheme(settings.soundTheme);
    await ReaderChannel.setSoundThemeVolume(settings.soundThemeVolume);
    await ReaderChannel.setVibrationFeedback(settings.vibrationFeedback);
    await ReaderChannel.setVibrationIntensity(
      settings.vibrationIntensity,
    );
    await ReaderChannel.setPageNavTypes(settings.pageNavTypes);
    await ReaderChannel.setViewNavTypes(settings.viewNavTypes);
    await ReaderChannel.setKeepNavType(
      settings.keepNavTypeOnWindowChange,
    );
    await ReaderChannel.setMultipartGestures(settings.multipartGestures);
    await ReaderChannel.setScrollAnnounce(settings.scrollAnnounce);
    await ReaderChannel.setAutoReadChat(settings.autoReadChat);
    await ReaderChannel.setGestureTheme(settings.gestureThemeJson);
    // Pengaturan baru dikirim lewat setPref umum (kunci sama dengan
    // kunci SharedPreferences di layanan native).
    final Map<String, Object> prefs = <String, Object>{
      'active_nav_type': settings.activeNavType,
      'explore_more_focus': settings.exploreMoreFocus,
      'speed_mode': settings.speedMode,
      'loop_navigation': settings.loopNavigation,
      'empty_prompt_before_loop': settings.emptyPromptBeforeLoop,
      'new_web_navigation': settings.newWebNavigation,
      'auto_scroll_page': settings.autoScrollPage,
      'auto_window_switch': settings.autoWindowSwitch,
      'object_explore_mode': settings.objectExploreMode,
      'list_item_navigation': settings.listItemNavigation,
      'single_tap_activate': settings.singleTapActivate,
      'lift_to_activate': settings.liftToActivate,
      'lift_wait_sound': settings.liftWaitSound,
      'direct_touch': settings.directTouch,
      'explore_lift_activate': settings.exploreLiftActivate,
      'long_press_action_menu': settings.longPressActionMenu,
      'show_unavailable_actions': settings.showUnavailableActions,
      'long_press_delay': settings.longPressDelay,
      'lift_to_activate_menu_option': settings.liftToActivateMenuOption,
      'lift_to_activate_nav_button': settings.liftToActivateNavButton,
      'volume_shortcut': settings.volumeShortcut,
      'show_volume_panel': settings.showVolumePanel,
      'volume_during_long_text': settings.volumeDuringLongText,
      'volume_up_short': settings.volumeUpShort,
      'volume_down_short': settings.volumeDownShort,
      'volume_both_pause': settings.volumeBothPause,
      'headset_button': settings.headsetButton,
      'arrow_keys_to_move': settings.arrowKeysToMove,
      'announce_focused_control': settings.announceFocusedControl,
      'read_page_element_types': settings.readPageElementTypes,
      'guess_unlabeled_label': settings.guessUnlabeledLabel,
      'read_unlabeled_index': settings.readUnlabeledIndex,
      'read_edit_hint': settings.readEditHint,
      'read_status_first': settings.readStatusFirst,
      'announce_changed_content': settings.announceChangedContent,
      'auto_read_screen': settings.autoReadScreen,
      'announce_window_title': settings.announceWindowTitle,
      'announce_caller': settings.announceCaller,
      'dictionary': settings.dictionaryJson,
      'filter_words': settings.filterWordsJson,
      'focus_content_mode': settings.focusContentMode,
      'speech_pause_ms': settings.speechPauseMs,
      'sound_move': settings.soundMove,
      'sound_select': settings.soundSelect,
      'sound_error': settings.soundError,
      'vib_pattern_move': settings.vibrationPatternMove,
      'vib_pattern_activate': settings.vibrationPatternActivate,
      'vib_pattern_back': settings.vibrationPatternBack,
      'vib_pattern_error': settings.vibrationPatternError,
      'vib_pattern_notification': settings.vibrationPatternNotification,
    };
    for (final MapEntry<String, Object> entry in prefs.entries) {
      await ReaderChannel.setPref(entry.key, entry.value);
    }
  } on PlatformException {
    // Layanan belum berjalan; pengaturan tetap tersimpan.
  }
}
