// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_kCTForegroundColorAttributeName(_ r: Recorder) {
    let _: CFString = kCTForegroundColorAttributeName
    r.record("compiled", true)
}
