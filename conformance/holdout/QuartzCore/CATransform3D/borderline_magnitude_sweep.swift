// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_borderline_magnitude_sweep(_ r: Recorder) {
    let directions: [(CGFloat, CGFloat, CGFloat)] = [(0, 0, 1), (1, 0, 1)]
    let lengths: [CGFloat] = [1.75e-7, 2.5e-7, 3.5e-7, 4.5e-7, 5.5e-7, 6.5e-7, 7.5e-7, 8.5e-7]
    for (index, direction) in directions.enumerated() {
        func rotation(_ length: CGFloat) -> CATransform3D {
            CATransform3DMakeRotation(0.75, length * direction.0, length * direction.1, length * direction.2)
        }
        func spatialBits(_ t: CATransform3D) -> [String] {
            [t.m11, t.m12, t.m13, t.m21, t.m22, t.m23, t.m31, t.m32, t.m33]
                .map { String(Double($0).bitPattern, radix: 16) }
        }
        r.record("sweep_\(index)", lengths.map { spatialBits(rotation($0)) })
        var low = Double(1e-7).bitPattern
        var high = Double(1e-6).bitPattern
        let identity = spatialBits(CATransform3DIdentity)
        while high - low > 1 {
            let middle = low + (high - low) / 2
            if spatialBits(rotation(CGFloat(Double(bitPattern: middle)))) == identity {
                low = middle
            } else {
                high = middle
            }
        }
        for (neighbor, input) in [low - 1, low, high, high + 1].enumerated() {
            r.record("neighbor_\(index)_\(neighbor)", [String(input, radix: 16)]
                + spatialBits(rotation(CGFloat(Double(bitPattern: input)))))
        }
    }
}
