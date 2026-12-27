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
                    let target = data + row * stride
                    if channels == 1 {
                        passAlphaAcross(across, scratch, target, width: width)
                    } else {
                        pass(across, scratch, target, count: width, step: channels, lanes: channels)
                    }
                }
            }
            if !down.isEmpty {
                let vectorColumns = channels == 1 && width >= SIMD8<Float>.scalarCount
                    ? passAlphaDown(down, data, width: width, height: height)
                    : 0
                for column in vectorColumns..<width {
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

private func pass(_ kernel: [Float], _ source: UnsafePointer<Float>, _ target: UnsafeMutablePointer<Float>,
                  count: Int, step: Int, lanes: Int, indices: Range<Int>? = nil) {
    let reach = kernel.count / 2
    kernel.withUnsafeBufferPointer { weights in
        let weights = weights.baseAddress!
        for index in indices ?? 0..<count {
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

// The interior taps for adjacent outputs read adjacent samples. The scalar
// pass handles the edges, where the order includes the clamped taps.
private func passAlphaAcross(_ kernel: [Float], _ source: UnsafePointer<Float>, _ target: UnsafeMutablePointer<Float>,
                             width: Int) {
    typealias Strip = SIMD8<Float>
    let lanes = Strip.scalarCount
    let reach = kernel.count / 2
    let first = min(reach, width)
    let end = first + max(0, width - reach - first) / lanes * lanes
    kernel.withUnsafeBufferPointer { weights in
        let weights = weights.baseAddress!
        for column in stride(from: first, to: end, by: lanes) {
            var sum = Strip.zero
            let start = source + column - reach
            for tap in 0..<kernel.count {
                let value = UnsafeRawPointer(start + tap).loadUnaligned(as: Strip.self)
                sum += weights[tap] * value
            }
            withUnsafeBytes(of: sum) { bytes in
                UnsafeMutableRawPointer(target + column).copyMemory(from: bytes.baseAddress!, byteCount: bytes.count)
            }
        }
    }
    pass(kernel, source, target, count: width, step: 1, lanes: 1, indices: 0..<first)
    pass(kernel, source, target, count: width, step: 1, lanes: 1, indices: end..<width)
}

// Read a strip of adjacent columns before writing it back. Each lane accumulates
// the same taps in the same order as the scalar pass.
private func passAlphaDown(_ kernel: [Float], _ data: UnsafeMutablePointer<Float>, width: Int, height: Int) -> Int {
    typealias Strip = SIMD8<Float>
    let lanes = Strip.scalarCount
    let columns = width - width % lanes
    let reach = kernel.count / 2
    var strip = [Strip](repeating: .zero, count: height)
    strip.withUnsafeMutableBufferPointer { strip in
        kernel.withUnsafeBufferPointer { weights in
            let source = strip.baseAddress!, weights = weights.baseAddress!
            for column in stride(from: 0, to: columns, by: lanes) {
                let base = data + column
                var occupied = SIMDMask<SIMD8<Int32>>(repeating: false)
                for row in 0..<height {
                    let samples = UnsafeRawPointer(base + row * width).loadUnaligned(as: Strip.self)
                    occupied = occupied .| (samples .!= .zero)
                    source[row] = samples
                }
                guard any(occupied) else { continue }
                for row in 0..<height {
                    var sum = Strip.zero
                    var offset = max(-reach, -row)
                    let end = min(reach, height - 1 - row)
                    while offset <= end {
                        sum += weights[offset + reach] * source[row + offset]
                        offset += 1
                    }
                    var beyond = -reach
                    while beyond < -row { sum += weights[beyond + reach] * source[0]; beyond += 1 }
                    beyond = height - row
                    while beyond <= reach { sum += weights[beyond + reach] * source[height - 1]; beyond += 1 }
                    let value = source[row].replacing(with: sum, where: occupied)
                    withUnsafeBytes(of: value) { bytes in
                        UnsafeMutableRawPointer(base + row * width)
                            .copyMemory(from: bytes.baseAddress!, byteCount: bytes.count)
                    }
                }
            }
        }
    }
    return columns
}
