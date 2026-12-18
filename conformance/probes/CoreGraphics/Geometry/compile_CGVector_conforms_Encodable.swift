// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_conforms_Encodable(_ r: Recorder) {
    func require<T: Encodable>(_ type: T.Type) {}
    require(CGVector.self)
    r.record("compiled", true)
}
