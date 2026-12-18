// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor:Sendable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColor_conforms_Sendable<T: Sendable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColor_conforms_Sendable(_ r: Recorder) {
    requires_compile_CGColor_conforms_Sendable(CGColor.self)
    let capture: (CGColor) -> (@Sendable () -> CGColor) = { value in { value } }
    _ = capture
    r.record("compiled", true)
}
