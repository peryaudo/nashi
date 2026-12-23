// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_typealias_UniChar(_ r: Recorder) {
    let _: UInt16.Type = UniChar.self
    let _: UniChar.Type = UInt16.self
    r.record("compiled", true)
}
