// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_typeID(_ r: Recorder) {
    let _: CFTypeID = CGShading.typeID
    r.record("compiles", true)
}
