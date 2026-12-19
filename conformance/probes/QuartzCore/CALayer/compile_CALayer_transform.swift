// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_transform(_ r: Recorder) {
    let _: (CALayer) -> CATransform3D = { $0.transform }
    let _: (CALayer, CATransform3D) -> Void = { $0.transform = $1 }
    r.record("compiled", true)
}
