// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontGetCapHeight(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetCapHeight
    r.record("compiled", true)
}
