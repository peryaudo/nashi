// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_large_title_unknown_raw(_ r: Recorder) {
    let item = UINavigationItem(title: "Library")
    let cases: [UINavigationItem.LargeTitleDisplayMode] = [.automatic, .always, .never, .inline]
    let rawValues = cases.map { $0.rawValue }
    for raw in [rawValues.min()! - 1, rawValues.max()! + 1, 42] {
        let candidate = UINavigationItem.LargeTitleDisplayMode(rawValue: raw)
        r.record("constructed" + String(raw), candidate?.rawValue)
        if let candidate {
            item.largeTitleDisplayMode = candidate
            r.record("assigned" + String(raw), item.largeTitleDisplayMode.rawValue)
        }
    }
}
