// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontOrientation_cases(_ r: Recorder) {
    let _: [CTFontOrientation] = [.default, .horizontal, .vertical]
    r.record("compiled", true)
}
