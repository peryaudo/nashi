// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_golden_wheat_field(_ r: Recorder) {
    var t = CATransform3DIdentity
    t.m21 = CGFloat.leastNonzeroMagnitude
    r.record("result", CATransform3DIsIdentity(t))
}
