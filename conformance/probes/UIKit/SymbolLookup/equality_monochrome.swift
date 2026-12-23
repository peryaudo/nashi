// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_monochrome(_ r: Recorder) {
    let pairs: [(String, UIImage.SymbolConfiguration, UIImage.SymbolConfiguration)] = [
        ("monochromeUnspecified", UIImage.SymbolConfiguration.preferringMonochrome(), UIImage.SymbolConfiguration.unspecified),
        ("monochromeTwice", UIImage.SymbolConfiguration.preferringMonochrome(), UIImage.SymbolConfiguration.preferringMonochrome()),
        ("multicolorUnspecified", UIImage.SymbolConfiguration.preferringMulticolor(), UIImage.SymbolConfiguration.unspecified),
        ("multicolorTwice", UIImage.SymbolConfiguration.preferringMulticolor(), UIImage.SymbolConfiguration.preferringMulticolor()),
        ("monoMulti", UIImage.SymbolConfiguration.preferringMonochrome(), UIImage.SymbolConfiguration.preferringMulticolor()),
        ("paletteSame", UIImage.SymbolConfiguration(paletteColors: [.red, .blue]), UIImage.SymbolConfiguration(paletteColors: [.red, .blue])),
        ("paletteOrder", UIImage.SymbolConfiguration(paletteColors: [.red, .blue]), UIImage.SymbolConfiguration(paletteColors: [.blue, .red])),
        ("hierarchicalSame", UIImage.SymbolConfiguration(hierarchicalColor: .red), UIImage.SymbolConfiguration(hierarchicalColor: .red)),
        ("hierarchicalPalette", UIImage.SymbolConfiguration(hierarchicalColor: .red), UIImage.SymbolConfiguration(paletteColors: [.red]))]
    for (label, a, b) in pairs {
        r.record(label, [a == b, a.isEqual(to: b), a.hash == b.hash, a === b])
    }
}
