// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_presentation(_ r: Recorder) {
    func require<T: CALayer>(_: T.Type) {
        let _: (T) -> T? = { $0.presentation() }
    }
    require(CALayer.self)
    r.record("compiled", true)
}
