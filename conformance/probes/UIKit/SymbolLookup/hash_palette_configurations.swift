// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_hash_palette_configurations(_ r: Recorder) {
    let palettes: [(String, [UIColor])] = [
        ("redBlue", [.red, .blue]), ("blueRed", [.blue, .red]), ("red", [.red]), ("green", [.green])]
    let base = UIImage.SymbolConfiguration(paletteColors: [.red, .blue])
    for (label, colors) in palettes {
        let c = UIImage.SymbolConfiguration(paletteColors: colors)
        r.record(label, [c == base, c.hash == base.hash])
    }
    let tiers = UIImage.SymbolConfiguration(hierarchicalColor: .red)
    r.record("hierarchical", [tiers == base, tiers.hash == base.hash])
}
