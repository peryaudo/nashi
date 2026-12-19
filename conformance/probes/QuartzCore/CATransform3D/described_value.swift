// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_described_value(_ r: Recorder) {
    r.record("description", String(describing: CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36)))
}
