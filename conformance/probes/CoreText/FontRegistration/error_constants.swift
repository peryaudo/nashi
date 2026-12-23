// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_error_constants(_ r: Recorder) {
    r.record("domain", kCTFontManagerErrorDomain as String)
    r.record("urlsKey", kCTFontManagerErrorFontURLsKey as String)
    var error: Unmanaged<CFError>?
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-fontreg-absent-for-domain.ttf")
    r.record("success", CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error))
    if let error, let value = error.takeRetainedValue() as? NSError {
        r.record("domainEqual", value.domain == kCTFontManagerErrorDomain as String)
    }
}
