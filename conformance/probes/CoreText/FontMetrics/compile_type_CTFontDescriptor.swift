// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_type_CTFontDescriptor(_ r: Recorder) {
    let _: CTFontDescriptor.Type = CTFontDescriptor.self
    r.record("compiled", true)
}
