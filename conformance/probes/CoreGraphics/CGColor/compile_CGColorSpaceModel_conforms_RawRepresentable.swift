// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel:RawRepresentable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorSpaceModel_conforms_RawRepresentable<T: RawRepresentable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_conforms_RawRepresentable(_ r: Recorder) {
    requires_compile_CGColorSpaceModel_conforms_RawRepresentable(CGColorSpaceModel.self)
    r.record("compiled", true)
}
