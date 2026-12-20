// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAlertStyle_alert(_ r: Recorder) {
    let _: UNAlertStyle = .alert
    let _: (UNAlertStyle) -> Bool = { value in
        if case .alert = value { return true }
        return false
    }
    r.record("compiles", true)
}
