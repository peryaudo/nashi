// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFArray.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_type_CFArray(_ r: Recorder) {
    let _: CFArray.Type = CFArray.self
    r.record("compiled", true)
}
