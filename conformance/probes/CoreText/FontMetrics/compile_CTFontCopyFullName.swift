// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontCopyFullName(_ r: Recorder) {
    let _: (CTFont) -> CFString = CTFontCopyFullName
    r.record("compiled", true)
}
