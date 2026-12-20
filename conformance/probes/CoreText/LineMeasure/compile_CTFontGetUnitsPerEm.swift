// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontGetUnitsPerEm(_ r: Recorder) {
    let _: (CTFont) -> UInt32 = CTFontGetUnitsPerEm
    r.record("compiled", true)
}
