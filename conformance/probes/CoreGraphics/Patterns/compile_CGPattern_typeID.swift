// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPattern_typeID(_ r: Recorder) {
    let _: CFTypeID = CGPattern.typeID
    r.record("compiles", true)
}
