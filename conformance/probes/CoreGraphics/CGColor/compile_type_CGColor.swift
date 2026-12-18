// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CGColor(_ r: Recorder) {
    let _: CGColor.Type = CGColor.self
    r.record("compiled", true)
}
