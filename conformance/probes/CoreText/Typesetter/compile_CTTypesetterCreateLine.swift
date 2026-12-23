// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterCreateLine(_ r: Recorder) {
    let _: (CTTypesetter, CFRange) -> CTLine = CTTypesetterCreateLine
    r.record("compiled", true)
}
