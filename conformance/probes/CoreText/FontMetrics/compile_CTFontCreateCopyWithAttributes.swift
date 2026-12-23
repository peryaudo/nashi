// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontCreateCopyWithAttributes(_ r: Recorder) {
    let _: (CTFont, CGFloat, UnsafePointer<CGAffineTransform>?, CTFontDescriptor?) -> CTFont = CTFontCreateCopyWithAttributes
    r.record("compiled", true)
}
