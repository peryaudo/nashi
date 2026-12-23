// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_type_CFOptionFlags(_ r: Recorder) {
    let _: UInt.Type = CFOptionFlags.self
    let _: CFOptionFlags.Type = UInt.self
    r.record("compiled", true)
}
