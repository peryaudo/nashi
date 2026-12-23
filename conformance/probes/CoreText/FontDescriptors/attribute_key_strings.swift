// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_attribute_key_strings(_ r: Recorder) {
    let attributes: [(String, CFString)] = [("URL", kCTFontURLAttribute), ("Name", kCTFontNameAttribute), ("DisplayName", kCTFontDisplayNameAttribute), ("FamilyName", kCTFontFamilyNameAttribute), ("StyleName", kCTFontStyleNameAttribute), ("Traits", kCTFontTraitsAttribute), ("Variation", kCTFontVariationAttribute), ("Size", kCTFontSizeAttribute), ("Matrix", kCTFontMatrixAttribute), ("CascadeList", kCTFontCascadeListAttribute), ("CharacterSet", kCTFontCharacterSetAttribute), ("Languages", kCTFontLanguagesAttribute), ("BaselineAdjust", kCTFontBaselineAdjustAttribute), ("MacintoshEncodings", kCTFontMacintoshEncodingsAttribute), ("Features", kCTFontFeaturesAttribute), ("FeatureSettings", kCTFontFeatureSettingsAttribute), ("FixedAdvance", kCTFontFixedAdvanceAttribute), ("Orientation", kCTFontOrientationAttribute), ("Format", kCTFontFormatAttribute), ("RegistrationScope", kCTFontRegistrationScopeAttribute), ("Priority", kCTFontPriorityAttribute), ("Enabled", kCTFontEnabledAttribute), ("Downloadable", kCTFontDownloadableAttribute), ("Downloaded", kCTFontDownloadedAttribute)]
    for (label, key) in attributes { r.record(label, key as String) }
    let traits: [(String, CFString)] = [("SymbolicTrait", kCTFontSymbolicTrait), ("WeightTrait", kCTFontWeightTrait), ("WidthTrait", kCTFontWidthTrait), ("SlantTrait", kCTFontSlantTrait)]
    for (label, key) in traits { r.record("trait." + label, key as String) }
}
