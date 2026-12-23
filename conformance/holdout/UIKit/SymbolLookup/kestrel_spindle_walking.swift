// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_kestrel_spindle_walking(_ r: Recorder) {
    let first = UIImage.SymbolConfiguration(paletteColors: [.orange, .purple])
    let second = UIImage.SymbolConfiguration(hierarchicalColor: .green)
    let result = first.applying(second)
    r.record("values", [result == first, result == second])
    let back = second.applying(first)
    r.record("back", [back == first, back == second])
}
