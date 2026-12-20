// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_show_previews_setting_raw_init(_ r: Recorder) {
    let cases: [(UNShowPreviewsSetting, String)] = [(.always, "always"), (.whenAuthenticated, "whenAuthenticated"), (.never, "never")]
    for input in Array(-1...5) + [10] {
        let value = UNShowPreviewsSetting(rawValue: input)
        r.record("case_\(input)", value.map { item in cases.first(where: { $0.0 == item })?.1 ?? "unknown" })
        r.record("raw_\(input)", value?.rawValue)
    }
}
