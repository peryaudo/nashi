// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_granite_shelf_edge(_ r: Recorder) {
    var t = CATransform3DIdentity
    t.m34 = CGFloat.leastNonzeroMagnitude
    r.record("result", CATransform3DIsAffine(t))
}
