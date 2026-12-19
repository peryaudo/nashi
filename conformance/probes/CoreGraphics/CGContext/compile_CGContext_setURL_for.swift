// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setURL_for(_ r: Recorder) {
    let _: (CGContext) -> (CFURL, CGRect) -> Void = CGContext.setURL(_:for:)
    r.record("compiles", true)
}
