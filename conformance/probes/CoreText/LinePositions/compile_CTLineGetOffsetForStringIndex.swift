// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineGetOffsetForStringIndex(_ r: Recorder) {
    let _: (CTLine, CFIndex, UnsafeMutablePointer<CGFloat>?) -> CGFloat = CTLineGetOffsetForStringIndex
    r.record("compiled", true)
}
