// SPDX-License-Identifier: Apache-2.0

// The blur of a canvas' filters; its compositing is CoreGraphics' (PixelRows.swift).

/// What a box blur sums: a sample of one plane, or the four of a pixel at once.
internal protocol Blurrable {
    static var none: Self { get }
    static func + (a: Self, b: Self) -> Self
    static func - (a: Self, b: Self) -> Self
    func divided(by length: Float) -> Self
    /// The boxes one after another along every row.
    static func acrossRows(_ plane: inout [Self], _ width: Int, _ height: Int, _ boxes: [(Int, Int)])
    /// The same down every column.
    static func downColumns(_ plane: inout [Self], _ width: Int, _ height: Int, _ boxes: [(Int, Int)])
}
extension Float: Blurrable {
    static var none: Float { 0 }
    func divided(by length: Float) -> Float { self / length }
    // Eight rows at once, a lane of a vector each: a running sum does not vectorize along its own row.
    static func acrossRows(_ plane: inout [Float], _ width: Int, _ height: Int, _ boxes: [(Int, Int)]) {
        guard !boxes.isEmpty else { return }
        var lanes = [SIMD8<Float>](repeating: .zero, count: width)
        for first in stride(from: 0, to: height, by: 8) {
            let rows = min(8, height - first)
            plane.withUnsafeMutableBufferPointer { plane in
                lanes.withUnsafeMutableBufferPointer { lanes in
                    for lane in 0..<rows {
                        for column in 0..<width { lanes[column][lane] = plane[(first + lane) * width + column] }
                    }
                }
            }
            alongOneRow(&lanes, boxes)
            plane.withUnsafeMutableBufferPointer { plane in
                lanes.withUnsafeBufferPointer { lanes in
                    for lane in 0..<rows {
                        for column in 0..<width { plane[(first + lane) * width + column] = lanes[column][lane] }
                    }
                }
            }
        }
    }
    static func downColumns(_ plane: inout [Float], _ width: Int, _ height: Int, _ boxes: [(Int, Int)]) {
        guard !boxes.isEmpty else { return }
        var lanes = [SIMD8<Float>](repeating: .zero, count: height)
        for first in stride(from: 0, to: width, by: 8) {
            let columns = min(8, width - first)
            plane.withUnsafeMutableBufferPointer { plane in
                for row in 0..<height {
                    var lane = SIMD8<Float>.zero
                    for column in 0..<columns { lane[column] = plane[row * width + first + column] }
                    lanes[row] = lane
                }
            }
            alongOneRow(&lanes, boxes)
            plane.withUnsafeMutableBufferPointer { plane in
                for row in 0..<height {
                    for column in 0..<columns { plane[row * width + first + column] = lanes[row][column] }
                }
            }
        }
    }
}
extension SIMD4<Float>: Blurrable {
    static var none: SIMD4<Float> { .zero }
    // By a vector: the division by a scalar is not made as one instruction.
    func divided(by length: Float) -> SIMD4<Float> { self / SIMD4<Float>(repeating: length) }
    static func acrossRows(_ plane: inout [SIMD4<Float>], _ width: Int, _ height: Int, _ boxes: [(Int, Int)]) {
        guard !boxes.isEmpty else { return }
        var line = [SIMD4<Float>](repeating: .zero, count: width)
        for row in 0..<height {
            for column in 0..<width { line[column] = plane[row * width + column] }
            alongOneRow(&line, boxes)
            for column in 0..<width { plane[row * width + column] = line[column] }
        }
    }
    static func downColumns(_ plane: inout [SIMD4<Float>], _ width: Int, _ height: Int, _ boxes: [(Int, Int)]) {
        guard !boxes.isEmpty else { return }
        var line = [SIMD4<Float>](repeating: .zero, count: height)
        for column in 0..<width {
            for row in 0..<height { line[row] = plane[row * width + column] }
            alongOneRow(&line, boxes)
            for row in 0..<height { plane[row * width + column] = line[row] }
        }
    }
}

/// Box blurs of one line, or of as many lines as a vector has lanes.
private func alongOneRow<Lanes: SIMD>(_ line: inout [Lanes], _ boxes: [(Int, Int)]) where Lanes.Scalar == Float {
    var other = line
    let last = line.count - 1
    for (back, ahead) in boxes {
        let length = Lanes(repeating: Float(back + ahead + 1))
        line.withUnsafeBufferPointer { source in
            other.withUnsafeMutableBufferPointer { target in
                var sum = Lanes.zero
                for index in -back...ahead { sum += source[min(last, max(0, index))] }
                for index in 0...last {
                    target[index] = sum / length
                    sum += source[min(last, index + ahead + 1)] - source[max(0, index - back)]
                }
            }
        }
        swap(&line, &other)
    }
}

/// Three box blurs, which approximate a Gaussian of this deviation in pixels
/// (https://www.w3.org/TR/SVG11/filters.html#feGaussianBlurElement); the edges are held beyond.
internal func blurred<Sample: Blurrable>(_ plane: [Sample], _ width: Int, _ height: Int,
                                        sigma: (x: Double, y: Double)) -> [Sample] {
    // Each box as the distances it reaches back and ahead; none for a deviation too small to spread.
    func boxes(_ sigma: Double) -> [(Int, Int)] {
        let size = Int((sigma * 3 * (2 * Double.pi).squareRoot() / 4 + 0.5).rounded(.down))
        guard size > 1 else { return [] }
        let half = size / 2
        return size % 2 == 1 ? [(half, half), (half, half), (half, half)] : [(half, half - 1), (half - 1, half), (half, half)]
    }
    guard width > 0, height > 0 else { return plane }
    var result = plane
    Sample.acrossRows(&result, width, height, boxes(sigma.x))
    Sample.downColumns(&result, width, height, boxes(sigma.y))
    return result
}
