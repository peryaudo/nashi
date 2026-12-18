// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace:Hashable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpace_conforms_Hashable<T: Hashable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpace_conforms_Hashable(_ r: Recorder) {
    requires_compile_CGColorSpace_conforms_Hashable(CGColorSpace.self)
    r.record("compiled", true)
}
