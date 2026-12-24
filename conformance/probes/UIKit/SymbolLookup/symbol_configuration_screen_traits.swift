// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_symbol_configuration_screen_traits(_ r: Recorder) {
    let plain = UIImage(systemName: "trash")!.symbolConfiguration
    let cases: [(String, UITraitCollection)] = [
        ("displayScale", UITraitCollection(displayScale: 3)),
        ("horizontal", UITraitCollection(horizontalSizeClass: .compact)),
        ("direction", UITraitCollection(layoutDirection: .leftToRight))]
    for (label, traits) in cases {
        let c = UIImage(systemName: "trash", compatibleWith: traits)!.symbolConfiguration
        r.record(label, c == plain)
    }
}
