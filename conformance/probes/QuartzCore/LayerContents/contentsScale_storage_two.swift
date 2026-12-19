// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_contentsScale_storage_two(_ r: Recorder) {
    let layer = CALayer()
    layer.contentsScale = 2
    r.record("stored", Double(layer.contentsScale))
}
