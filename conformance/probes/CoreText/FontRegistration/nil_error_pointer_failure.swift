// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_nil_error_pointer_failure(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-fontreg-nil-pointer-absent.ttf")
    r.record("register", CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil))
    r.record("unregister", CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil))
}
