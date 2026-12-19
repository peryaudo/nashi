// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_reflected_type(_ r: Recorder) {
    r.record("type", String(reflecting: CATransform3D.self))
}
