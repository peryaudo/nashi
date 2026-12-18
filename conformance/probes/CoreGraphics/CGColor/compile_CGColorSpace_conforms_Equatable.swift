// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace:Equatable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpace_conforms_Equatable<T: Equatable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpace_conforms_Equatable(_ r: Recorder) {
    requires_compile_CGColorSpace_conforms_Equatable(CGColorSpace.self)
    r.record("compiled", true)
}
