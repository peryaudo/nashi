// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_decode(_ r: Recorder) {
    let _: (CGImage) -> UnsafePointer<CGFloat>? = { $0.decode }
    r.record("compiles", true)
}
