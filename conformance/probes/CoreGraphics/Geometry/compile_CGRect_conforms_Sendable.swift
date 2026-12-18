// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_conforms_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) {}
    require(CGRect.self)
    r.record("compiled", true)
}
