// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_conforms_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(CGAffineTransformComponents.self)
    r.record("compiled", true)
}
