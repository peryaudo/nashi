// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElementType_conforms_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(CGPathElementType.self)
    r.record("compiled", true)
}
