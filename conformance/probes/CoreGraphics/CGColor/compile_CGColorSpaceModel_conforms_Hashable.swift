// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel:Hashable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpaceModel_conforms_Hashable<T: Hashable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_conforms_Hashable(_ r: Recorder) {
    requires_compile_CGColorSpaceModel_conforms_Hashable(CGColorSpaceModel.self)
    r.record("compiled", true)
}
