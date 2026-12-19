// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_identity_special(_ r: Recorder) {
    let original = CATransform3DIdentity
    var negativeZero = original
    negativeZero.m12 = -0.0
    var nan = original
    nan.m11 = .nan
    r.record("results", [CATransform3DIsIdentity(original), CATransform3DIsIdentity(CATransform3D()), CATransform3DIsIdentity(negativeZero), CATransform3DIsIdentity(nan)])
}
