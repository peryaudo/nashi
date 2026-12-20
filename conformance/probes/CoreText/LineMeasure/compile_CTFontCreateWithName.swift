// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CTFontCreateWithName(_ r: Recorder) {
    let _: (CFString, CGFloat, UnsafePointer<CGAffineTransform>?) -> CTFont = CTFontCreateWithName
    r.record("compiled", true)
}
