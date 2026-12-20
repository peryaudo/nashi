// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAlertStyle_none(_ r: Recorder) {
    let _: UNAlertStyle = .none
    let _: (UNAlertStyle) -> Bool = { value in
        if case .none = value { return true }
        return false
    }
    r.record("compiles", true)
}
