// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFArray.==(_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CFArray_equal(_ r: Recorder) {
    let _: (CFArray, CFArray) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
