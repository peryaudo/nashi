// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterCreateLineWithOffset(_ r: Recorder) {
    let _: (CTTypesetter, CFRange, Double) -> CTLine = CTTypesetterCreateLineWithOffset
    r.record("compiled", true)
}
