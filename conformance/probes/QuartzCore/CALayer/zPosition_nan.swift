// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_zPosition_nan(_ r: Recorder) {
    let layer = CALayer()
    layer.zPosition = .nan
    r.record("stored", Double(layer.zPosition))
}
