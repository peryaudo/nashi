// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_compile_CTFontManagerUnregisterFontURLs(_ r: Recorder) {
    let _: (CFArray, CTFontManagerScope, ((CFArray, Bool) -> Bool)?) -> Void = CTFontManagerUnregisterFontURLs
    r.record("compiled", true)
}
