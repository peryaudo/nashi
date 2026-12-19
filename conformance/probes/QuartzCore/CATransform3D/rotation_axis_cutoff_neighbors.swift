// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_rotation_axis_cutoff_neighbors(_ r: Recorder) {
    let directions: [(CGFloat, CGFloat)] = [(1, 0), (1, 1), (0.6, 0.8)]
    let lengths: [CGFloat] = [1.5e-7, 2e-7, 3e-7, 4e-7, 5e-7, 6e-7, 7e-7, 8e-7, 9e-7]
    for (index, direction) in directions.enumerated() {
        func rotation(_ length: CGFloat) -> CATransform3D {
            CATransform3DMakeRotation(1, length * direction.0, length * direction.1, 0)
        }
        func spatialBits(_ t: CATransform3D) -> [String] {
            [t.m11, t.m12, t.m13, t.m21, t.m22, t.m23, t.m31, t.m32, t.m33]
                .map { String(Double($0).bitPattern, radix: 16) }
        }
        r.record("sweep_\(index)", lengths.map { spatialBits(rotation($0)) })

        // Positive finite Double bit patterns are ordered by magnitude.
        // Locate adjacent inputs on opposite sides of the observed cutoff.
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
            let length = CGFloat(Double(bitPattern: input))
            let x = length * direction.0
            let y = length * direction.1
            r.record("neighbor_\(index)_\(neighbor)", [
                String(input, radix: 16),
                String(Double(x * x + y * y).bitPattern, radix: 16)
            ] + spatialBits(rotation(length)))
        }
    }
}
