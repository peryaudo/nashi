// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CFString(_ r: Recorder) {
    let _: CFString.Type = CFString.self
    r.record("compiled", true)
}
