// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_equal_special(_ r: Recorder) {
    let original = CATransform3DIdentity
    var negativeZero = original
    negativeZero.m12 = -0.0
    var nan = original
    nan.m11 = .nan
    let copy = nan
    r.record("results", [CATransform3DEqualToTransform(original, negativeZero), CATransform3DEqualToTransform(nan, nan), CATransform3DEqualToTransform(nan, copy)])
}
