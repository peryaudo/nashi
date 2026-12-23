// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_compile_CTFontManagerCopyAvailableFontFamilyNames(_ r: Recorder) {
    let _: () -> CFArray = CTFontManagerCopyAvailableFontFamilyNames
    r.record("compiled", true)
}
