// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_font_weight_to_symbol_weight(_ r: Recorder) {
    let values: [CGFloat] = [-1, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.115, 0.2, 0.23, 0.265, 0.3, 0.35, 0.4, 0.48, 0.5, 0.56, 0.59, 0.62, 0.7, 1]
    for (n, v) in values.enumerated() {
        r.record(String(n), UIFont.Weight(rawValue: v).symbolWeight().rawValue)
    }
}
