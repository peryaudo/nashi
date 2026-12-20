// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_SearchBarPlacement_raw_values(_ r: Recorder) {
    let cases: [UINavigationItem.SearchBarPlacement] = [.automatic, .stacked, .inline, .integrated, .integratedButton, .integratedCentered]
    let values = cases.map { $0.rawValue }
    r.record("cases", values)
    r.record("domain", ((values.min()! - 1)...(values.max()! + 1)).map { UINavigationItem.SearchBarPlacement(rawValue: $0)?.rawValue ?? Int.min })
}
