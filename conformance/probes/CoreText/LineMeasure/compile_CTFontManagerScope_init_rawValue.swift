// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerScope_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CTFontManagerScope? = CTFontManagerScope.init(rawValue:)
    r.record("compiled", true)
}
