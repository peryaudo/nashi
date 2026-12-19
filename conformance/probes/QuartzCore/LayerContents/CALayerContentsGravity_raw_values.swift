// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_CALayerContentsGravity_raw_values(_ r: Recorder) {
    let values: [CALayerContentsGravity] = [.resize, .resizeAspect, .resizeAspectFill, .center, .left, .right, .top, .bottom, .topLeft, .topRight, .bottomLeft, .bottomRight]
    r.record("strings", values.map { $0.rawValue })
}
