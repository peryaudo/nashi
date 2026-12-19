// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class CustomLayerForView: CALayer {}
@MainActor
private final class CustomViewForLayer: UIView {
    override class var layerClass: AnyClass { CustomLayerForView.self }
}

@MainActor
func probe_UIKit_UIView_layerClass_override(_ r: Recorder) {
    let v = CustomViewForLayer()
    r.record("class", v.layer is CustomLayerForView)
    r.record("identity", v.layer === v.layer)
}
