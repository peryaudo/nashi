// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_quarry_lantern_resting(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(font: UIFont.systemFont(ofSize: 34, weight: .semibold))
    let d = UIImage.SymbolConfiguration(pointSize: 34, weight: .semibold)
    r.record("values", [c == d, c.isEqual(to: d), c.hash == d.hash,
                        c == UIImage.SymbolConfiguration(pointSize: 34)])
}
