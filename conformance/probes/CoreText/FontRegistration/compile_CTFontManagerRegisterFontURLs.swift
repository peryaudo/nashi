// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_compile_CTFontManagerRegisterFontURLs(_ r: Recorder) {
    let _: (CFArray, CTFontManagerScope, Bool, ((CFArray, Bool) -> Bool)?) -> Void = CTFontManagerRegisterFontURLs
    r.record("compiled", true)
}
