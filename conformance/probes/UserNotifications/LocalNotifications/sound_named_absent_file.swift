// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_sound_named_absent_file(_ r: Recorder) {
    let first = UNNotificationSound(named: UNNotificationSoundName("no-such-file.caf"))
    let second = UNNotificationSound(named: UNNotificationSoundName("no-such-file.caf"))
    let other = UNNotificationSound(named: UNNotificationSoundName("another.caf"))
    r.record("same", first === second)
    r.record("equalNames", first == second)
    r.record("equalHash", first.hashValue == second.hashValue)
    r.record("differentNames", first == other)
    r.record("namedEqualsDefault", first == UNNotificationSound.default)
}
