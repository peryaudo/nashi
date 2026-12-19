// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_type_CGBitmapContextReleaseDataCallback(_ r: Recorder) {
    let _: CGBitmapContextReleaseDataCallback = { (_: UnsafeMutableRawPointer?, _: UnsafeMutableRawPointer?) in }
    r.record("compiles", true)
}
