// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_endPage(_ r: Recorder) {
    let _: (CGContext) -> () -> Void = CGContext.endPage
    r.record("compiles", true)
}
