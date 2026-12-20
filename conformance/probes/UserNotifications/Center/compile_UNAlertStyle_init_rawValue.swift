// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAlertStyle_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UNAlertStyle? = { UNAlertStyle(rawValue: $0) }
    r.record("compiles", true)
}
