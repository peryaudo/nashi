// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineEnumerateCaretOffsets(_ r: Recorder) {
    let _: (CTLine, @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void) -> Void = CTLineEnumerateCaretOffsets
    r.record("compiled", true)
}
