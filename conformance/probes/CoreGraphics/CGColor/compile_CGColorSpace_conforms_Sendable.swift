// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace:Sendable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpace_conforms_Sendable<T: Sendable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpace_conforms_Sendable(_ r: Recorder) {
    requires_compile_CGColorSpace_conforms_Sendable(CGColorSpace.self)
    let capture: (CGColorSpace) -> (@Sendable () -> CGColorSpace) = { value in { value } }
    _ = capture
    r.record("compiled", true)
}
