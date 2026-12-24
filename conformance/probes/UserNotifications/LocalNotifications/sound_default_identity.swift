// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_sound_default_identity(_ r: Recorder) {
    let first = UNNotificationSound.default
    let second = UNNotificationSound.default
    r.record("same", first === second)
    r.record("equal", first == second)
    r.record("equalHash", first.hashValue == second.hashValue)
    let content = UNMutableNotificationContent()
    content.sound = first
    r.record("storedEqual", content.sound == first)
    r.record("storedSame", content.sound === first)
}
