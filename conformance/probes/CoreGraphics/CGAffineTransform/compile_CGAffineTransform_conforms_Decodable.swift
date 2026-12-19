// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_conforms_Decodable(_ r: Recorder) {
    func require<T: Decodable>(_: T.Type) {}
    require(CGAffineTransform.self)
    r.record("compiled", true)
}
