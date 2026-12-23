// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_fennel_spindle_resting(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration.preferringMulticolor()
    let d = UIImage.SymbolConfiguration.preferringMonochrome()
    r.record("values", [c == d, c == .unspecified, d == .unspecified, c.applying(d) == d, d.applying(c) == c])
}
