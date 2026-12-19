// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFArray.hash(into:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CFArray_hash(_ r: Recorder) {
    let _: (CFArray, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
