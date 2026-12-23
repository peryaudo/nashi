// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_symbol_onto_plain(_ r: Recorder) {
    let symbol = UIImage.SymbolConfiguration(pointSize: 34, weight: .bold, scale: .large)
    let plain = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let result = plain.applying(symbol)
    r.record("symbolClass", result is UIImage.SymbolConfiguration)
    r.record("equalsArgument", result.isEqual(symbol))
    r.record("equalsReceiver", result.isEqual(plain))
    r.record("style", result.traitCollection?.userInterfaceStyle.rawValue ?? -9)
    let image = UIImage(systemName: "trash", withConfiguration: result)!
    r.record("imageConfigurationEqualsArgument", image.symbolConfiguration == symbol)
    r.record("imageUnspecified", image.symbolConfiguration == .unspecified)
}
