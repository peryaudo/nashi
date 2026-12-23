// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_name_key_constants(_ r: Recorder) {
    let _: [CFString] = [
        kCTFontCopyrightNameKey,
        kCTFontFamilyNameKey,
        kCTFontSubFamilyNameKey,
        kCTFontStyleNameKey,
        kCTFontUniqueNameKey,
        kCTFontFullNameKey,
        kCTFontVersionNameKey,
        kCTFontPostScriptNameKey,
        kCTFontTrademarkNameKey,
        kCTFontManufacturerNameKey,
        kCTFontDesignerNameKey,
        kCTFontDescriptionNameKey,
        kCTFontVendorURLNameKey,
        kCTFontDesignerURLNameKey,
        kCTFontLicenseNameKey,
        kCTFontLicenseURLNameKey,
        kCTFontSampleTextNameKey,
        kCTFontPostScriptCIDNameKey,
    ]
    r.record("compiled", true)
}
