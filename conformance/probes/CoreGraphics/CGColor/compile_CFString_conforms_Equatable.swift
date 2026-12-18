// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString:Equatable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CFString_conforms_Equatable<T: Equatable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CFString_conforms_Equatable(_ r: Recorder) {
    requires_compile_CFString_conforms_Equatable(CFString.self)
    r.record("compiled", true)
}
