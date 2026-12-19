// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_CALayerContentsGravity_roundtrip(_ r: Recorder) {
    let values: [CALayerContentsGravity] = [.resize, .resizeAspect, .resizeAspectFill, .center, .left, .right, .top, .bottom, .topLeft, .topRight, .bottomLeft, .bottomRight]
    r.record("equal", values.map { CALayerContentsGravity(rawValue: $0.rawValue) == $0 })
    r.record("unique", Set(values).count)
}
