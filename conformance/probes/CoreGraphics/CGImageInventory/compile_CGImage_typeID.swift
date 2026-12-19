// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_typeID(_ r: Recorder) {
    let _: CFTypeID = CGImage.typeID
    r.record("compiles", true)
}
