// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_currentPointOfPath(_ r: Recorder) {
    let _: KeyPath<CGContext, CGPoint> = \CGContext.currentPointOfPath
    r.record("compiles", true)
}
