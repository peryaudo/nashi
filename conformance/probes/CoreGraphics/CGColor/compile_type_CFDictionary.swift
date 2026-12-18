// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFDictionary.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CFDictionary(_ r: Recorder) {
    let _: CFDictionary.Type = CFDictionary.self
    r.record("compiled", true)
}
