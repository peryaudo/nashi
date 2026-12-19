// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_contentsGravity_storage_unknown(_ r: Recorder) {
    let layer = CALayer()
    layer.contentsGravity = CALayerContentsGravity(rawValue: "custom-value")
    r.record("stored", layer.contentsGravity.rawValue)
}
