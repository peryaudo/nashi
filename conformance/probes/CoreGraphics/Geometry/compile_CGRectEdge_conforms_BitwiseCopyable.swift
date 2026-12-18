// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_conforms_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ type: T.Type) {}
    require(CGRectEdge.self)
    r.record("compiled", true)
}
