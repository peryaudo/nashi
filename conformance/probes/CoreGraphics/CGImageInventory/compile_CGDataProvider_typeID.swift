// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGDataProvider_typeID(_ r: Recorder) {
    let _: CFTypeID = CGDataProvider.typeID
    r.record("compiles", true)
}
