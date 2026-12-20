// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {}

@MainActor
func probe_UserNotifications_Center_delegate_weak(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    defer { center.delegate = nil }
    weak var weakObject: ExampleDelegate?
    autoreleasepool {
        let object = ExampleDelegate()
        weakObject = object
        center.delegate = object
    }
    r.record("released", weakObject == nil)
    r.record("nil", center.delegate == nil)
}
