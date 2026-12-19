// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_tiny_turn_increment_ladder(_ r: Recorder) {
    var angle = CGFloat(1e-7).nextDown
    for index in 0...24 {
        for (side, input) in [angle, -angle].enumerated() {
            let t = CATransform3DMakeRotation(input, 1, 0, 0)
            let entries = [t.m22, t.m23, t.m32, t.m33]
            r.record("neighbor_\(index)_\(side)", [String(Double(input).bitPattern, radix: 16)]
                + entries.map { String(Double($0).bitPattern, radix: 16) })
        }
        angle = angle.nextUp
    }
}
