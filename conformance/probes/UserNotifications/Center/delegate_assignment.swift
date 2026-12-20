// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {}

@MainActor
func probe_UserNotifications_Center_delegate_assignment(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    defer { center.delegate = nil }
    let object = ExampleDelegate()
    center.delegate = object
    r.record("identical", center.delegate === object)
    withExtendedLifetime(object) {}
}
