// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_flush(_ r: Recorder) {
    let _: (CGContext) -> () -> Void = CGContext.flush
    r.record("compiles", true)
}
