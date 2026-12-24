// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_tone_labels_and_reply_strings(_ r: Recorder) {
    let names = ["", " spaced name.caf ", "folder/ring.wav"].map { UNNotificationSoundName($0) }
    r.record("raw", names.map { $0.rawValue })
    r.record("equal", names[1] == UNNotificationSoundName(rawValue: " spaced name.caf "))
    r.record("identifiers", [UNNotificationDismissActionIdentifier, UNNotificationDefaultActionIdentifier])
    r.record("standardRepeatedlyShared", UNNotificationSound.default === UNNotificationSound.default)
}
