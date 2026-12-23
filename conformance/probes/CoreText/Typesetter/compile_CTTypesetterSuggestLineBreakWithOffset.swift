// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterSuggestLineBreakWithOffset(_ r: Recorder) {
    let _: (CTTypesetter, CFIndex, Double, Double) -> CFIndex = CTTypesetterSuggestLineBreakWithOffset
    r.record("compiled", true)
}
