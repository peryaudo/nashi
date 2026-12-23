// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_symbol_configuration_other_traits(_ r: Recorder) {
    let plain = UIImage(systemName: "trash")!.symbolConfiguration
    let cases: [(String, UITraitCollection)] = [
        ("displayScale", UITraitCollection(displayScale: 2)),
        ("horizontal", UITraitCollection(horizontalSizeClass: .regular)),
        ("direction", UITraitCollection(layoutDirection: .rightToLeft)),
        ("level", UITraitCollection(userInterfaceLevel: .elevated))]
    for (label, traits) in cases {
        let c = UIImage(systemName: "trash", compatibleWith: traits)!.symbolConfiguration
        r.record(label, [c == plain, c == UIImage.SymbolConfiguration.unspecified])
    }
}
