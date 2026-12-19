// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_replaceSublayer_missing_boundary(_ r: Recorder) {
    let parent = CALayer(), old = CALayer(), new = CALayer(), outside = CALayer()
    parent.addSublayer(old)
    r.record("outsideParent", outside.superlayer == nil)
    r.record("oldParent", old.superlayer === parent)
    parent.replaceSublayer(old, with: new)
    r.record("replacement", parent.sublayers?.first === new)
    r.record("detached", old.superlayer == nil)
}
