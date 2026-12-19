// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_type_CGPatternDrawPatternCallback(_ r: Recorder) {
    let _: CGPatternDrawPatternCallback = { (_: UnsafeMutableRawPointer?, _: CGContext) in }
    r.record("compiles", true)
}
