// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontCopyDisplayName(_ r: Recorder) {
    let _: (CTFont) -> CFString = CTFontCopyDisplayName
    r.record("compiled", true)
}
