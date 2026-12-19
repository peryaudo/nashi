// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_addSublayer_cycle_boundary(_ r: Recorder) {
    let a = CALayer(), b = CALayer(), c = CALayer()
    a.addSublayer(b)
    b.addSublayer(c)
    r.record("ancestor", a.superlayer == nil)
    r.record("descendant", c.superlayer === b)
    r.record("middle", b.superlayer === a)
}
