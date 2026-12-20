// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_back_button_unknown_raw(_ r: Recorder) {
    let item = UINavigationItem(title: "Library")
    let cases: [UINavigationItem.BackButtonDisplayMode] = [.default, .generic, .minimal]
    let rawValues = cases.map { $0.rawValue }
    for raw in [rawValues.min()! - 1, rawValues.max()! + 1, 42] {
        let candidate = UINavigationItem.BackButtonDisplayMode(rawValue: raw)
        r.record("constructed" + String(raw), candidate?.rawValue)
        if let candidate {
            item.backButtonDisplayMode = candidate
            r.record("assigned" + String(raw), item.backButtonDisplayMode.rawValue)
        }
    }
}
