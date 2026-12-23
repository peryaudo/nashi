// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetterCreateWithAttributedString(_ r: Recorder) {
    let _: (CFAttributedString) -> CTTypesetter = CTTypesetterCreateWithAttributedString
    r.record("compiled", true)
}
