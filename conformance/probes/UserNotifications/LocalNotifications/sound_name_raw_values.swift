// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_sound_name_raw_values(_ r: Recorder) {
    let short = UNNotificationSoundName("bell.wav")
    let labeled = UNNotificationSoundName(rawValue: "bell.wav")
    r.record("short", short.rawValue)
    r.record("labeled", labeled.rawValue)
    r.record("equal", short == labeled)
    r.record("empty", UNNotificationSoundName("").rawValue)
    r.record("different", short == UNNotificationSoundName("Bell.wav"))
}
