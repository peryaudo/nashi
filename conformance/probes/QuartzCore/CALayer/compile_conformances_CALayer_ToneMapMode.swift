// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_conformances_CALayer_ToneMapMode(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
        require(CALayer.ToneMapMode.self)
    }
    r.record("compiled", true)
}
