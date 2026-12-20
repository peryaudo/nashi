// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontGetSize(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetSize
    r.record("compiled", true)
}
