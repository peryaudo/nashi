// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontManagerScope_process(_ r: Recorder) {
    let _: CTFontManagerScope = .process
    r.record("compiled", true)
}
