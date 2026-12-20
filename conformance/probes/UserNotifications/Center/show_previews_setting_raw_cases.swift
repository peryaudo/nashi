// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_show_previews_setting_raw_cases(_ r: Recorder) {
    let cases: [UNShowPreviewsSetting] = [.always, .whenAuthenticated, .never]
    r.record("raw_values", cases.map { $0.rawValue })
}
