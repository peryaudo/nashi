// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lichen_lantern_resting(_ r: Recorder) {
    let dark = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let symbol = UIImage.SymbolConfiguration(textStyle: .title3)
    let merged = symbol.applying(dark)
    r.record("values", [merged is UIImage.SymbolConfiguration, merged == symbol])
    r.record("style", merged.traitCollection?.userInterfaceStyle.rawValue ?? -9)
}
