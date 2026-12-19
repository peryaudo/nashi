// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_isOpaque_storage(_ r: Recorder) {
    let layer = CALayer()
    layer.isOpaque = true
    r.record("true", layer.isOpaque)
    layer.isOpaque = false
    r.record("false", layer.isOpaque)
}
