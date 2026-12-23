// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_alder_lantern_climbing(_ r: Recorder) {
    let a = UIImage.SymbolConfiguration(weight: .light)
    let copy = a.copy() as! UIImage.SymbolConfiguration
    r.record("values", [copy == a, copy === a, copy.hash == a.hash, a.isEqual(to: nil),
                        UIImage.SymbolConfiguration.unspecified.isEqual(to: nil)])
}
