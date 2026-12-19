// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_identity_composition(_ r: Recorder) {
    let t = CATransform3DMakeTranslation(3, -5, 7)
    r.record("results", [CATransform3DIsIdentity(CATransform3DMakeRotation(0, 1, 2, 3)), CATransform3DIsIdentity(CATransform3DMakeRotation(2 * .pi, 0, 0, 1)), CATransform3DIsIdentity(CATransform3DConcat(t, CATransform3DInvert(t)))])
}
