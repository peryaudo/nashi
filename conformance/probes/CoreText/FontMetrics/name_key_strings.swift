// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_name_key_strings(_ r: Recorder) {
    r.record("Copyright", kCTFontCopyrightNameKey as String)
    r.record("Family", kCTFontFamilyNameKey as String)
    r.record("SubFamily", kCTFontSubFamilyNameKey as String)
    r.record("Style", kCTFontStyleNameKey as String)
    r.record("Unique", kCTFontUniqueNameKey as String)
    r.record("Full", kCTFontFullNameKey as String)
    r.record("Version", kCTFontVersionNameKey as String)
    r.record("PostScript", kCTFontPostScriptNameKey as String)
    r.record("Trademark", kCTFontTrademarkNameKey as String)
    r.record("Manufacturer", kCTFontManufacturerNameKey as String)
    r.record("Designer", kCTFontDesignerNameKey as String)
    r.record("Description", kCTFontDescriptionNameKey as String)
    r.record("VendorURL", kCTFontVendorURLNameKey as String)
    r.record("DesignerURL", kCTFontDesignerURLNameKey as String)
    r.record("License", kCTFontLicenseNameKey as String)
    r.record("LicenseURL", kCTFontLicenseURLNameKey as String)
    r.record("SampleText", kCTFontSampleTextNameKey as String)
    r.record("PostScriptCID", kCTFontPostScriptCIDNameKey as String)
}
