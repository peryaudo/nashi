// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_type_CTFontOrientation(_ r: Recorder) {
    let _: CTFontOrientation.Type = CTFontOrientation.self
    r.record("compiled", true)
}
