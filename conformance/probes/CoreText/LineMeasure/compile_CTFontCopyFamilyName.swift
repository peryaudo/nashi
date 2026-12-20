// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontCopyFamilyName(_ r: Recorder) {
    let _: (CTFont) -> CFString = CTFontCopyFamilyName
    r.record("compiled", true)
}
