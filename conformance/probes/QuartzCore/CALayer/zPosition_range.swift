// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_zPosition_range(_ r: Recorder) {
    let layer = CALayer()
    layer.zPosition = 1e39
    r.record("stored", Double(layer.zPosition))
}
