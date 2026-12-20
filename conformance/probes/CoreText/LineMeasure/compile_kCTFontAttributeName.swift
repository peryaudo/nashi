// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_kCTFontAttributeName(_ r: Recorder) {
    let _: CFString = kCTFontAttributeName
    r.record("compiled", true)
}
