// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.frame = CGRect(x: .infinity, y: 20, width: 40, height: 50)
    r.record("stored", layer.frame)
}
