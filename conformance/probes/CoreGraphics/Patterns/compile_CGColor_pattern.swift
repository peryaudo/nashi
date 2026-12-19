// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGColor_pattern(_ r: Recorder) {
    let _: KeyPath<CGColor, CGPattern?> = \CGColor.pattern
    r.record("compiles", true)
}
