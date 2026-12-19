// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addDestination_at(_ r: Recorder) {
    let _: (CGContext) -> (CFString, CGPoint) -> Void = CGContext.addDestination(_:at:)
    r.record("compiles", true)
}
