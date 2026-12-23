// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_key_constants(_ r: Recorder) {
    let attributeKeys: [CFString] = [
        kCTFontURLAttribute, kCTFontNameAttribute, kCTFontDisplayNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute, kCTFontTraitsAttribute, kCTFontVariationAttribute, kCTFontSizeAttribute, kCTFontMatrixAttribute, kCTFontCascadeListAttribute, kCTFontCharacterSetAttribute, kCTFontLanguagesAttribute, kCTFontBaselineAdjustAttribute, kCTFontMacintoshEncodingsAttribute, kCTFontFeaturesAttribute, kCTFontFeatureSettingsAttribute, kCTFontFixedAdvanceAttribute, kCTFontOrientationAttribute, kCTFontFormatAttribute, kCTFontRegistrationScopeAttribute, kCTFontPriorityAttribute, kCTFontEnabledAttribute, kCTFontDownloadableAttribute, kCTFontDownloadedAttribute,
    ]
    let traitKeys: [CFString] = [kCTFontSymbolicTrait, kCTFontWeightTrait, kCTFontWidthTrait, kCTFontSlantTrait]
    let _: Int = kCTFontClassMaskShift
    r.record("compiled", attributeKeys.count == 24 && traitKeys.count == 4)
}
