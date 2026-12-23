// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_key_unknown_strings(_ r: Recorder) {
    r.record("attribute", UIFontDescriptor.AttributeName(rawValue: "NashiUnknown").rawValue)
    r.record("trait", UIFontDescriptor.TraitKey(rawValue: "").rawValue)
    r.record("design", UIFontDescriptor.SystemDesign(rawValue: "NashiUnknown").rawValue)
    r.record("attributeEqualsConstant",
             UIFontDescriptor.AttributeName(rawValue: UIFontDescriptor.AttributeName.family.rawValue) == .family)
    r.record("traitEqualsConstant",
             UIFontDescriptor.TraitKey(rawValue: UIFontDescriptor.TraitKey.weight.rawValue) == .weight)
    r.record("designEqualsConstant",
             UIFontDescriptor.SystemDesign(rawValue: UIFontDescriptor.SystemDesign.serif.rawValue) == .serif)
}
