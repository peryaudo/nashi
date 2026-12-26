// SPDX-License-Identifier: Apache-2.0

// The Gaussian filter of `View.blur` and `View.shadow`: the sampled kernel, cut off at three standard
// deviations, along x and then along y.
internal import NashiRuntime
import Glibc

/// How far the filter carries a sample.
package func nashiGaussianReach(sigma: Double) -> Int { Int((3 * sigma).rounded(.up)) }

private func kernel(_ sigma: Double) -> [Float] {
    let reach = nashiGaussianReach(sigma: sigma)
    guard reach > 0 else { return [] }
    let weights = (-reach...reach).map { offset -> Float in
        let x = Double(offset) / sigma
        return Float(exp(-0.5 * x * x))
    }
    let total = weights.reduce(0, +)
    return weights.map { $0 / total }
}

/// Filters `channels` interleaved planes of `width` by `height` samples, row by row, by these
/// deviations in samples across and down. Beyond the edges the samples at the edge go on.
package func nashiGaussianBlur(_ samples: inout [Float], width: Int, height: Int, channels: Int,
                               sigmaX: Double, sigmaY: Double) {
    guard width > 0, height > 0, sigmaX.isFinite, sigmaY.isFinite, sigmaX <= 1024.0, sigmaY <= 1024.0,
          samples.count == width * height * channels else {
        nashiUnimplemented("View.blur(radius:opaque:)")
    }
    let across = kernel(sigmaX), down = kernel(sigmaY)
    guard !across.isEmpty || !down.isEmpty else { return }
    let stride = width * channels
    var line = [Float](repeating: 0, count: max(stride, height * channels))
    samples.withUnsafeMutableBufferPointer { samples in
        line.withUnsafeMutableBufferPointer { line in
            let data = samples.baseAddress!, scratch = line.baseAddress!
            if !across.isEmpty {
                for row in 0..<height where !isZero(data + row * stride, stride) {
                    scratch.update(from: data + row * stride, count: stride)
                    pass(across, scratch, data + row * stride, count: width, step: channels, lanes: channels)
                }
            }
            if !down.isEmpty {
                for column in 0..<width {
                    let start = data + column * channels
                    for index in 0..<height {
                        (scratch + index * channels).update(from: start + index * stride, count: channels)
                    }
                    if !isZero(scratch, height * channels) {
                        pass(down, scratch, start, count: height, step: stride, lanes: channels)
                    }
                }
            }
        }
    }
}

/// Whether nothing is there to spread; most of a layer's samples are not drawn on.
private func isZero(_ samples: UnsafeMutablePointer<Float>, _ count: Int) -> Bool {
    var index = 0
    while index < count {
        if samples[index] != 0 { return false }
        index += 1
    }
    return true
}

private func pass(_ kernel: [Float], _ source: UnsafeMutablePointer<Float>, _ target: UnsafeMutablePointer<Float>,
                  count: Int, step: Int, lanes: Int) {
    let reach = kernel.count / 2
    kernel.withUnsafeBufferPointer { weights in
        let weights = weights.baseAddress!
        for index in 0..<count {
            let out = target + index * step
            for lane in 0..<lanes {
                var sum: Float = 0
                var offset = max(-reach, -index)
                let end = min(reach, count - 1 - index)
                while offset <= end {
                    sum += weights[offset + reach] * source[(index + offset) * lanes + lane]
                    offset += 1
                }
                // The samples at the edges stand for those beyond.
                var beyond = -reach
                while beyond < -index { sum += weights[beyond + reach] * source[lane]; beyond += 1 }
                beyond = count - index
                while beyond <= reach { sum += weights[beyond + reach] * source[(count - 1) * lanes + lane]; beyond += 1 }
                out[lane] = sum
            }
        }
    }
}
