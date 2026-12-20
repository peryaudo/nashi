// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerScope_none(_ r: Recorder) {
    let _: CTFontManagerScope = .none
    r.record("compiled", true)
}
