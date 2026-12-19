// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_view_defaults(_ r: Recorder) {
    let view = UIView(frame: .zero)
    let layer = view.layer
    func components(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
    }
    r.record("nil", layer.contents == nil)
    r.record("gravity", layer.contentsGravity.rawValue)
    r.record("rect", components(layer.contentsRect))
    r.record("center", components(layer.contentsCenter))
    r.record("scale", Double(layer.contentsScale))
    r.record("opaque", layer.isOpaque)
    r.record("flips", [layer.contentsAreFlipped(), layer.isGeometryFlipped])
    r.record("filters", [layer.magnificationFilter.rawValue, layer.minificationFilter.rawValue])
    r.record("bias", Double(layer.minificationFilterBias))
    r.record("viewOpaque", view.isOpaque)
}
