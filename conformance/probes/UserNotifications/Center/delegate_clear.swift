// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {}

@MainActor
func probe_UserNotifications_Center_delegate_clear(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    defer { center.delegate = nil }
    let object = ExampleDelegate()
    center.delegate = object
    center.delegate = nil
    r.record("nil", center.delegate == nil)
    withExtendedLifetime(object) {}
}
