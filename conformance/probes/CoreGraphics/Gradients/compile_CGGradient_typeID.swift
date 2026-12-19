// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradient_typeID(_ r: Recorder) {
    let _: CFTypeID = CGGradient.typeID
    r.record("compiles", true)
}
