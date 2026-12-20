// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_type_CFURL(_ r: Recorder) {
    let _: CFURL.Type = CFURL.self
    r.record("compiled", true)
}
