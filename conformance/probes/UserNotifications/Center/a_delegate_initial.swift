// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_a_delegate_initial(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    defer { center.delegate = nil }
    r.record("nil", center.delegate == nil)
}
