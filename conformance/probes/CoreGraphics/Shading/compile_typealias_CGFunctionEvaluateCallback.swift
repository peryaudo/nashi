// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_typealias_CGFunctionEvaluateCallback(_ r: Recorder) {
    let callback: CGFunctionEvaluateCallback = { _, _, _ in }
    let _: @convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CGFloat>, UnsafeMutablePointer<CGFloat>) -> Void = callback
    r.record("compiles", true)
}
