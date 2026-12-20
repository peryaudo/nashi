// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_type_CTFontManagerScope(_ r: Recorder) {
    let _: CTFontManagerScope.Type = CTFontManagerScope.self
    r.record("compiled", true)
}
