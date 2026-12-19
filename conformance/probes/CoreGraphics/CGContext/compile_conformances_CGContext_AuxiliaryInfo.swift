// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

private func requiresAuxiliaryInfoConformances<T: Hashable & Sendable>(_: T.Type) {}

func probe_CoreGraphics_CGContext_compile_conformances_CGContext_AuxiliaryInfo(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        requiresAuxiliaryInfoConformances(CGContext.AuxiliaryInfo.self)
    }
    r.record("compiles", true)
}
