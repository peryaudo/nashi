// SPDX-License-Identifier: Apache-2.0

// The arithmetic of premultiplied RGBA pixels, a whole row at a time, rounded as Pixman rounds it
// in a normal blend. A pixel is one word with red in its lowest byte and alpha in its highest, as
// it lies in memory. SwiftUI's canvas draws with these too.

/// Red and blue, or green and alpha, each times `factor` / 255 to the nearest.
@inline(__always) private func scaledPair(_ pair: UInt32, _ factor: UInt32) -> UInt32 {
    let t = pair &* factor &+ 0x0080_0080
    return ((t &+ ((t >> 8) & 0x00FF_00FF)) >> 8) & 0x00FF_00FF
}

@inline(__always) private func saturatedPair(_ a: UInt32, _ b: UInt32) -> UInt32 {
    var t = a &+ b
    t |= 0x0100_0100 &- ((t >> 8) & 0x00FF_00FF)
    return t & 0x00FF_00FF
}

/// Each byte of `value` times `factor` / 255 to the nearest.
@inline(__always) private func scaled(_ value: UInt32, _ factor: UInt32) -> UInt32 {
    scaledPair(value & 0x00FF_00FF, factor) | scaledPair((value >> 8) & 0x00FF_00FF, factor) << 8
}

/// Source over destination.
@inline(__always) func over(_ source: UInt32, _ destination: UInt32, alphaShift: UInt32 = 24) -> UInt32 {
    let rest = 255 - (source >> alphaShift & 255)
    let low = saturatedPair(scaledPair(destination & 0x00FF_00FF, rest), source & 0x00FF_00FF)
    let high = saturatedPair(scaledPair((destination >> 8) & 0x00FF_00FF, rest), (source >> 8) & 0x00FF_00FF)
    return low | high << 8
}

/// The part `weight` / 255 of the way from `old` to `new`, each byte to the nearest.
@inline(__always) private func between(_ old: UInt32, _ new: UInt32, _ weight: UInt32) -> UInt32 {
    let rest = 255 - weight
    var result: UInt32 = 0
    var shift: UInt32 = 0
    while shift < 32 {
        let byte = (((old >> shift) & 255) &* rest &+ ((new >> shift) & 255) &* weight &+ 127) / 255
        result |= byte << shift
        shift &+= 8
    }
    return result
}

@inline(__always) private func mapped(_ value: UInt32, _ table: UnsafeBufferPointer<UInt8>) -> UInt32 {
    UInt32(table[Int(value & 255)]) | UInt32(table[Int((value >> 8) & 255)]) << 8
        | UInt32(table[Int((value >> 16) & 255)]) << 16 | UInt32(table[Int(value >> 24)]) << 24
}

/// What an operation puts into the pixels of its rectangle.
package enum NashiPixelSource {
    case solid(UInt32)
    /// One word for each pixel of the rectangle, row by row.
    case each([UInt32])
}

/// Composites a source on the destination rows with the normal mode: where `weights` says how far,
/// and every byte of the source first through `faded`, a table of 256.
package func nashiCompositeRows(_ source: NashiPixelSource, sourceStride: Int, sourceStart: Int,
                                weights: [UInt8]?, faded: [UInt8]?,
                                into destination: UnsafeMutableRawPointer, stride: Int, width: Int, height: Int) {
    guard width > 0, height > 0 else { return }
    @inline(__always) func rows(_ pixel: (Int) -> UInt32) {
        for row in 0..<height {
            let line = (destination + row * stride).assumingMemoryBound(to: UInt32.self)
            let start = sourceStart + row * sourceStride
            guard let weights else {
                for column in 0..<width {
                    let value = pixel(start + column)
                    if value == 0 { continue }
                    line[column] = value >> 24 == 255 ? value : over(value, line[column])
                }
                continue
            }
            weights.withUnsafeBufferPointer { weights in
                for column in 0..<width {
                    let weight = UInt32(weights[start + column])
                    if weight == 0 { continue }
                    let value = pixel(start + column), old = line[column]
                    let new = value >> 24 == 255 ? value : over(value, old)
                    line[column] = weight == 255 ? new : between(old, new, weight)
                }
            }
        }
    }
    let table = faded ?? []
    table.withUnsafeBufferPointer { table in
        switch source {
        case .solid(let color):
            let value = table.isEmpty ? color : mapped(color, table)
            rows { _ in value }
        case .each(let pixels):
            pixels.withUnsafeBufferPointer { pixels in
                if table.isEmpty { rows { pixels[$0] } } else { rows { mapped(pixels[$0], table) } }
            }
        }
    }
}

/// Every byte of each pixel times the pixel's coverage.
package func nashiCovered(_ source: NashiPixelSource, by coverage: [UInt8]) -> [UInt32] {
    @inline(__always) func part(_ value: UInt32, _ factor: UInt8) -> UInt32 {
        factor == 0 ? 0 : factor == 255 ? value : scaled(value, UInt32(factor))
    }
    switch source {
    case .solid(let color): return coverage.map { part(color, $0) }
    case .each(let pixels): return zip(pixels, coverage).map { part($0, $1) }
    }
}

/// A row of source pixels on a row of the destination, through a mask of the image's own kind:
/// the source times `amount`, then over.
package func nashiMaskedRow(_ source: UnsafePointer<UInt32>, amounts: UnsafePointer<UInt32>,
                            on line: UnsafeMutablePointer<UInt32>, count: Int) {
    for column in 0..<count {
        let amount = amounts[column] >> 24
        if amount == 0 { continue }
        let value = amount == 255 ? source[column] : scaled(source[column], amount)
        if value == 0 { continue }
        line[column] = value >> 24 == 255 ? value : over(value, line[column])
    }
}

/// The pixel of four values of 0 to 255, each to the nearest byte.
package func nashiPixel(_ value: SIMD4<Float>) -> UInt32 {
    // Converting a whole vector to integers is far slower than one value at a time, and adding a half
    // before cutting off would round up what lies just below one.
    @inline(__always) func byte(_ v: Float) -> UInt32 {
        let v = min(255, max(0, v)), whole = UInt32(v)
        return v - Float(whole) >= 0.5 ? whole + 1 : whole
    }
    return byte(value.x) | byte(value.y) << 8 | byte(value.z) << 16 | byte(value.w) << 24
}

package func nashiPixel(_ value: SIMD4<Double>) -> UInt32 {
    @inline(__always) func byte(_ v: Double) -> UInt32 {
        let v = min(255, max(0, v)), whole = UInt32(v)
        return v - Double(whole) >= 0.5 ? whole + 1 : whole
    }
    return byte(value.x) | byte(value.y) << 8 | byte(value.z) << 16 | byte(value.w) << 24
}

/// A row laid over a row with the normal mode.
package func nashiOverRow(_ source: UnsafePointer<UInt32>, faded: [UInt8]?, on line: UnsafeMutablePointer<UInt32>, count: Int) {
    let table = faded ?? []
    table.withUnsafeBufferPointer { table in
        for column in 0..<count {
            var value = source[column]
            if value == 0 { continue }
            if !table.isEmpty { value = mapped(value, table) }
            line[column] = value >> 24 == 255 ? value : over(value, line[column])
        }
    }
}
