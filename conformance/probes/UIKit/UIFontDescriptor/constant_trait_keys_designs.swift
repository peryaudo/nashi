// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_constant_trait_keys_designs(_ r: Recorder) {
    r.record("slant", UIFontDescriptor.TraitKey.slant.rawValue)
    r.record("symbolic", UIFontDescriptor.TraitKey.symbolic.rawValue)
    r.record("weight", UIFontDescriptor.TraitKey.weight.rawValue)
    r.record("width", UIFontDescriptor.TraitKey.width.rawValue)
    r.record("default", UIFontDescriptor.SystemDesign.default.rawValue)
    r.record("rounded", UIFontDescriptor.SystemDesign.rounded.rawValue)
    r.record("monospaced", UIFontDescriptor.SystemDesign.monospaced.rawValue)
    r.record("serif", UIFontDescriptor.SystemDesign.serif.rawValue)
}
