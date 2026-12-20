// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAlertStyle_rawValue(_ r: Recorder) {
    let _: (UNAlertStyle) -> Int = { $0.rawValue }
    r.record("compiles", true)
}
