// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_convert_point_from(_ r: Recorder) {
    let _: (CALayer, CGPoint, CALayer?) -> CGPoint = { $0.convert($1, from: $2) }
    r.record("compiled", true)
}
