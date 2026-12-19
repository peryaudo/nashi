// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_addSublayer_self_boundary(_ r: Recorder) {
    let layer = CALayer()
    r.record("initialParent", layer.superlayer == nil)
    r.record("initialChildren", layer.sublayers == nil)
    let child = CALayer()
    layer.addSublayer(child)
    r.record("childParent", child.superlayer === layer)
}
