// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterSuggestLineBreak(_ r: Recorder) {
    let _: (CTTypesetter, CFIndex, Double) -> CFIndex = CTTypesetterSuggestLineBreak
    r.record("compiled", true)
}
