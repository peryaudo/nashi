// SPDX-License-Identifier: Apache-2.0

// The blur of a canvas' filters; its compositing is CoreGraphics' (PixelRows.swift).

/// What a box blur sums: a sample of one plane, or the four of a pixel at once.
internal protocol Blurrable {
    static var none: Self { get }
    static func + (a: Self, b: Self) -> Self
    static func - (a: Self, b: Self) -> Self
    func divided(by length: Float) -> Self
}
extension Float: Blurrable {
    static var none: Float { 0 }
    func divided(by length: Float) -> Float { self / length }
}
extension SIMD4<Float>: Blurrable {
    static var none: SIMD4<Float> { .zero }
    // By a vector: the division by a scalar is not made as one instruction.
    func divided(by length: Float) -> SIMD4<Float> { self / SIMD4<Float>(repeating: length) }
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
    var line = [Sample](repeating: .none, count: width)
    for (back, ahead) in boxes(sigma.x) {
        let length = Float(back + ahead + 1)
        result.withUnsafeMutableBufferPointer { result in
            line.withUnsafeMutableBufferPointer { line in
                for row in 0..<height {
                    let start = row * width
                    for column in 0..<width { line[column] = result[start + column] }
                    var sum = Sample.none
                    for index in -back...ahead { sum = sum + line[min(width - 1, max(0, index))] }
                    for index in 0..<width {
                        result[start + index] = sum.divided(by: length)
                        sum = sum + (line[min(width - 1, max(0, index + ahead + 1))] - line[max(0, min(width - 1, index - back))])
                    }
                }
            }
        }
    }
    // Down, all columns at once: a row is read where it lies in memory.
    let down = boxes(sigma.y)
    guard !down.isEmpty else { return result }
    var other = result
    var sums = [Sample](repeating: .none, count: width)
    for (back, ahead) in down {
        let length = Float(back + ahead + 1)
        result.withUnsafeBufferPointer { source in
            other.withUnsafeMutableBufferPointer { target in
                sums.withUnsafeMutableBufferPointer { sums in
                    for column in 0..<width { sums[column] = .none }
                    for index in -back...ahead {
                        let start = min(height - 1, max(0, index)) * width
                        for column in 0..<width { sums[column] = sums[column] + source[start + column] }
                    }
                    for row in 0..<height {
                        let enters = min(height - 1, max(0, row + ahead + 1)) * width
                        let leaves = max(0, min(height - 1, row - back)) * width
                        for column in 0..<width {
                            target[row * width + column] = sums[column].divided(by: length)
                            sums[column] = sums[column] + (source[enters + column] - source[leaves + column])
                        }
                    }
                }
            }
        }
        swap(&result, &other)
    }
    return result
}
