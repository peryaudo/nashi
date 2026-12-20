// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontGetXHeight(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetXHeight
    r.record("compiled", true)
}
