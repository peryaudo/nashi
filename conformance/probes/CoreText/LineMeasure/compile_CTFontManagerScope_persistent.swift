// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerScope_persistent(_ r: Recorder) {
    let _: CTFontManagerScope = .persistent
    r.record("compiled", true)
}
