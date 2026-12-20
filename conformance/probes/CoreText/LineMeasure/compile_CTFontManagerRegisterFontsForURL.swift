// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerRegisterFontsForURL(_ r: Recorder) {
    let _: (CFURL, CTFontManagerScope, UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool = CTFontManagerRegisterFontsForURL
    r.record("compiled", true)
}
