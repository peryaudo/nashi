// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor:Equatable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColor_conforms_Equatable<T: Equatable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColor_conforms_Equatable(_ r: Recorder) {
    requires_compile_CGColor_conforms_Equatable(CGColor.self)
    r.record("compiled", true)
}
