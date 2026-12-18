// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_conforms_CustomReflectable(_ r: Recorder) {
    func require<T: CustomReflectable>(_ type: T.Type) {}
    require(CGPoint.self)
    r.record("compiled", true)
}
