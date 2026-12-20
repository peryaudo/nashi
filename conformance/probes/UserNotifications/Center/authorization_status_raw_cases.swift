// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_authorization_status_raw_cases(_ r: Recorder) {
    let cases: [UNAuthorizationStatus] = [.notDetermined, .denied, .authorized, .provisional, .ephemeral]
    r.record("raw_values", cases.map { $0.rawValue })
}
