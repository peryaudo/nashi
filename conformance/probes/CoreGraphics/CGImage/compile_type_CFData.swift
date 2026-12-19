// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CFData(_ r: Recorder) {
    let _: CFData.Type = CFData.self
    r.record("compiles", true)
}
