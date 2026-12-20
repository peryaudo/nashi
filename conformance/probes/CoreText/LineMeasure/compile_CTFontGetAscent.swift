// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontGetAscent(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetAscent
    r.record("compiled", true)
}
