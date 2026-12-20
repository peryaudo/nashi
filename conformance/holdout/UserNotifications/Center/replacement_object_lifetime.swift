// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {}

@MainActor
func probe_UserNotifications_Center_replacement_object_lifetime(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    defer { center.delegate = nil }
    let first = ExampleDelegate()
    let second = ExampleDelegate()
    center.delegate = first
    center.delegate = second
    r.record("identical", center.delegate === second)
    center.delegate = nil
    r.record("nil", center.delegate == nil)
    withExtendedLifetime((first, second)) {}
}
