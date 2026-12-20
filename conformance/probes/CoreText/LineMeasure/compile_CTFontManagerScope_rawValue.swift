// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerScope_rawValue(_ r: Recorder) {
    let _: (CTFontManagerScope) -> UInt32 = { $0.rawValue }
    r.record("compiled", true)
}
