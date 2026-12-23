// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterCreateWithAttributedStringAndOptions(_ r: Recorder) {
    let _: (CFAttributedString, CFDictionary?) -> CTTypesetter? = CTTypesetterCreateWithAttributedStringAndOptions
    r.record("compiled", true)
}
