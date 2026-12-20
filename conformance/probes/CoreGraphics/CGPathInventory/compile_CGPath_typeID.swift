// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPathInventory_compile_CGPath_typeID(_ r: Recorder) {
    let _: CFTypeID = CGPath.typeID
    r.record("compiles", true)
}
