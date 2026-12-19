// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_typeID(_ r: Recorder) {
    let _: () -> CFTypeID = { CGContext.typeID }
    r.record("compiles", true)
}
