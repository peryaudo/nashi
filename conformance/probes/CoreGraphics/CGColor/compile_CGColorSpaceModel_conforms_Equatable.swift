// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel:Equatable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpaceModel_conforms_Equatable<T: Equatable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_conforms_Equatable(_ r: Recorder) {
    requires_compile_CGColorSpaceModel_conforms_Equatable(CGColorSpaceModel.self)
    r.record("compiled", true)
}
