// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_rotation_sine_cutoff_neighbors(_ r: Recorder) {
    var angle: CGFloat = 1e-7
    for index in 0...20 {
        for (side, input) in [angle, -angle].enumerated() {
            let t = CATransform3DMakeRotation(input, 0, 0, 1)
            let entries = [t.m11, t.m12, t.m21, t.m22]
            r.record("neighbor_\(index)_\(side)", [String(Double(input).bitPattern, radix: 16)]
                + entries.map { String(Double($0).bitPattern, radix: 16) })
        }
        angle = angle.nextUp
    }
}
