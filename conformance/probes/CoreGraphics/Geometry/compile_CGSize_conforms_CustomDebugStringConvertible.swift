// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_conforms_CustomDebugStringConvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require(CGSize.self)
    r.record("compiled", true)
}
