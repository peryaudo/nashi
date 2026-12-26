// SPDX-License-Identifier: Apache-2.0

// The Gaussian filter of SwiftUI's blurs and shadows: three passes of the extended box filter of
// Gwosdek, Grewenig, Bruhn and Weickert, "Theoretical Foundations of Gaussian Convolution by
// Extended Box Filtering" (2011), whose variance is that of the Gaussian at every deviation.
internal import NashiRuntime

/// A box of `2 * radius + 1` samples with `edge` of one more at each end.
private struct ExtendedBox {
    let radius: Int
    let edge: Float

    init?(sigma: Double) {
        let variance = sigma * sigma / 3
        guard variance > 0 else { return nil }
        let r = (0.5 * (12 * variance + 1).squareRoot() - 0.5).rounded(.down)
        radius = Int(r)
        edge = Float((2 * r + 1) * (r * (r + 1) - 3 * variance) / (6 * (variance - (r + 1) * (r + 1))))
    }
}

/// How far three passes carry a sample.
package func nashiGaussianReach(sigma: Double) -> Int {
    ExtendedBox(sigma: sigma).map { 3 * ($0.radius + 1) } ?? 0
}

/// Filters `channels` interleaved planes of `width` by `height` samples, row by row, by these
/// deviations in samples across and down. Beyond the edges the samples at the edge go on.
package func nashiGaussianBlur(_ samples: inout [Float], width: Int, height: Int, channels: Int,
                               sigmaX: Double, sigmaY: Double) {
    guard width > 0, height > 0, sigmaX.isFinite, sigmaY.isFinite, sigmaX <= 65536.0, sigmaY <= 65536.0,
          samples.count == width * height * channels else {
        nashiUnimplemented("View.blur(radius:opaque:)")
    }
    let across = ExtendedBox(sigma: sigmaX), down = ExtendedBox(sigma: sigmaY)
    guard across != nil || down != nil else { return }
    var other = [Float](repeating: 0, count: samples.count)
    let stride = width * channels
    samples.withUnsafeMutableBufferPointer { samples in
        other.withUnsafeMutableBufferPointer { other in
            var sums = [Float](repeating: 0, count: stride)
            sums.withUnsafeMutableBufferPointer { sums in
                let data = samples.baseAddress!, scratch = other.baseAddress!, sum = sums.baseAddress!
                if let across {
                    for row in 0..<height {
                        var from = data + row * stride, to = scratch + row * stride
                        for _ in 0..<3 {
                            pass(across, from, to, count: width, step: channels, lanes: channels, sum: sum)
                            swap(&from, &to)
                        }
                        // An odd number of passes leaves the row in the scratch.
                        (data + row * stride).update(from: from, count: stride)
                    }
                }
                if let down {
                    var from = data, to = scratch
                    for _ in 0..<3 {
                        pass(down, from, to, count: height, step: stride, lanes: stride, sum: sum)
                        swap(&from, &to)
                    }
                    data.update(from: from, count: samples.count)
                }
            }
        }
    }
}

/// One box over `count` positions `step` apart, of `lanes` adjacent samples each.
private func pass(_ box: ExtendedBox, _ source: UnsafeMutablePointer<Float>, _ target: UnsafeMutablePointer<Float>,
                  count: Int, step: Int, lanes: Int, sum: UnsafeMutablePointer<Float>) {
    let radius = box.radius, edge = box.edge
    let scale = 1 / (Float(2 * radius + 1) + 2 * edge)
    let last = count - 1
    sum.update(repeating: 0, count: lanes)
    // The window of the first position: the first sample stands for all before it.
    for lane in 0..<lanes { sum[lane] = Float(radius) * source[lane] }
    for index in 0...radius {
        let line = source + min(index, last) * step
        for lane in 0..<lanes { sum[lane] += line[lane] }
    }
    for index in 0..<count {
        let before = source + max(0, index - radius - 1) * step
        let after = source + min(last, index + radius + 1) * step
        let leaving = source + max(0, index - radius) * step
        let out = target + index * step
        for lane in 0..<lanes {
            out[lane] = (sum[lane] + edge * (before[lane] + after[lane])) * scale
            sum[lane] += after[lane] - leaving[lane]
        }
    }
}
