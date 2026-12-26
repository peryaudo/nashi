// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_CTTextTab_members(_ r: Recorder) {
    let _: (CTTextTab, CTTextTab) -> Bool = { $0 == $1 }
    let _: (CTTextTab, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let _: (CTTextTab) -> Int = { $0.hashValue }
    let _: CFString = kCTTabColumnTerminatorsAttributeName
    let _: (CTTextAlignment, Double, CFDictionary?) -> CTTextTab = CTTextTabCreate
    let _: (CTTextTab) -> CTTextAlignment = CTTextTabGetAlignment
    let _: (CTTextTab) -> Double = CTTextTabGetLocation
    let _: (CTTextTab) -> CFDictionary? = CTTextTabGetOptions
    let _: () -> CFTypeID = CTTextTabGetTypeID

    r.record("compiled", true)
}
