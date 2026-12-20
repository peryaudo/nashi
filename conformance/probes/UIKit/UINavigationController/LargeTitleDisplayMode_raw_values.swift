// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_LargeTitleDisplayMode_raw_values(_ r: Recorder) {
    let cases: [UINavigationItem.LargeTitleDisplayMode] = [.automatic, .always, .never, .inline]
    let values = cases.map { $0.rawValue }
    r.record("cases", values)
    r.record("domain", ((values.min()! - 1)...(values.max()! + 1)).map { UINavigationItem.LargeTitleDisplayMode(rawValue: $0)?.rawValue ?? Int.min })
}
