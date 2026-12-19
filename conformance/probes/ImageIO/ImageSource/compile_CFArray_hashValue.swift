// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFArray.hashValue.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CFArray_hashValue(_ r: Recorder) {
    let _: (CFArray) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
