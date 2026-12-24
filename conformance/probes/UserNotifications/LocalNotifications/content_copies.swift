// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_copies(_ r: Recorder) {
    let source = UNMutableNotificationContent()
    source.title = "original"
    let copy = source.copy() as! NSObject
    let mutable = source.mutableCopy() as! NSObject
    r.record("copyIsMutableClass", copy is UNMutableNotificationContent)
    r.record("copyIsSame", copy === source)
    r.record("copyEqual", copy.isEqual(source))
    r.record("mutableIsMutableClass", mutable is UNMutableNotificationContent)
    r.record("mutableIsSame", mutable === source)
    r.record("mutableEqual", mutable.isEqual(source))
    let again = (copy as? UNNotificationContent)?.mutableCopy() as? UNMutableNotificationContent
    again?.title = "edited"
    source.title = "changed"
    r.record("copyTitle", (copy as? UNNotificationContent)?.title)
    r.record("mutableTitle", (mutable as? UNNotificationContent)?.title)
    r.record("secondGeneration", again?.title)
}
