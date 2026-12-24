// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_duplicated_payload_stays_independent(_ r: Recorder) {
    let source = UNMutableNotificationContent()
    source.subtitle = "kept subtitle"
    source.badge = 4
    source.sound = UNNotificationSound(named: UNNotificationSoundName("chime.aiff"))
    let frozen = source.copy() as? UNNotificationContent
    let holder = UNNotificationRequest(identifier: "holder", content: source, trigger: nil)
    r.record("equalBefore", frozen.map { $0 == source })
    source.subtitle = "rewritten"
    source.badge = nil
    r.record("copySubtitle", frozen?.subtitle)
    r.record("copyBadge", frozen?.badge?.intValue)
    r.record("copyHasSound", frozen?.sound != nil)
    r.record("requestSubtitle", holder.content.subtitle)
    r.record("requestBadge", holder.content.badge?.intValue)
    r.record("requestSameObject", holder.content === source)
}
