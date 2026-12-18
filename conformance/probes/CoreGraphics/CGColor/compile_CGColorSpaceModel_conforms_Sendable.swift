// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel:Sendable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpaceModel_conforms_Sendable<T: Sendable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_conforms_Sendable(_ r: Recorder) {
    requires_compile_CGColorSpaceModel_conforms_Sendable(CGColorSpaceModel.self)
    r.record("compiled", true)
}
