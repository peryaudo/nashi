// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_opaque_default(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    r.record("view", v.isOpaque)
    r.record("layer", v.layer.isOpaque)
}
