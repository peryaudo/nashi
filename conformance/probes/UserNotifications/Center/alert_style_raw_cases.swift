// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_alert_style_raw_cases(_ r: Recorder) {
    let cases: [UNAlertStyle] = [.none, .banner, .alert]
    r.record("raw_values", cases.map { $0.rawValue })
}
