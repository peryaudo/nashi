// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_typealias_CGFunctionReleaseInfoCallback(_ r: Recorder) {
    let callback: CGFunctionReleaseInfoCallback = { _ in }
    let _: @convention(c) (UnsafeMutableRawPointer?) -> Void = callback
    r.record("compiles", true)
}
