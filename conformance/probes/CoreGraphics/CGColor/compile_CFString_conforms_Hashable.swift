// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString:Hashable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CFString_conforms_Hashable<T: Hashable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CFString_conforms_Hashable(_ r: Recorder) {
    requires_compile_CFString_conforms_Hashable(CFString.self)
    r.record("compiled", true)
}
