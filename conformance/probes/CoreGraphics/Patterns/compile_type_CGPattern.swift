// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_type_CGPattern(_ r: Recorder) {
    let _: CGPattern.Type = CGPattern.self
    r.record("compiles", true)
}
