// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_borderColor_default_components(_ r: Recorder) {
    let color = CALayer().borderColor
    r.record("space", color?.colorSpace?.name as String?)
    r.record("count", color?.numberOfComponents)
    r.record("components", color?.components?.map { Double($0) })
    r.record("equal", color == CALayer().borderColor)
}
