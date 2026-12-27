// SPDX-License-Identifier: Apache-2.0

internal import FoundationEssentials

struct ImageByteRows {
    let bytes: Data
    let start: Int
    let stride: Int
    let components: Int
    let red: Int
    let green: Int
    let blue: Int
    let alpha: Int?
    let straight: Bool
}

extension CGContext {
    /// Returns the destination rows that need no further drawing.
    func drawUnscaledRows(_ source: ImageByteRows, width: Int, height: Int, origin: CGPoint,
                          flipX: Bool, flipY: Bool, rows: Range<Int>, coverage: [UInt8]) -> Set<Int> {
        let left = origin.x - CGFloat(flipX ? width : 0)
        let top = CGFloat(pixelHeight) - origin.y - CGFloat(flipY ? 0 : height)
        let clip = state.clip
        let channels = drawingChannels
        let pixelBytes = drawingPixelBytes
        let shifts = (0..<4).map { UInt32(8 * (channels.firstIndex(of: $0) ?? 0)) }
        let alphaShift = shifts[3]
        let matching = pixelBytes == 4 && source.components == 4 && !flipX
            && source.red * 8 == shifts[0] && source.green * 8 == shifts[1]
            && source.blue * 8 == shifts[2] && source.alpha.map { $0 * 8 == alphaShift } == true
        let grayAlpha = pixelBytes == 2
        return source.bytes.withUnsafeBytes { buffer in
            let inputAddress = UInt(bitPattern: buffer.baseAddress!)
            let outputAddress = UInt(bitPattern: drawingStorage)
            // Shared storage must keep the sample and write order of the original path.
            if inputAddress <= outputAddress {
                guard outputAddress - inputAddress >= UInt(buffer.count) else { return [] }
            } else {
                guard inputAddress - outputAddress >= UInt(drawingStride * pixelHeight) else { return [] }
            }
            var finished = Set<Int>()
            for row in rows {
                guard let span = Self.reach(of: coverage, row: row, width: pixelWidth) else {
                    finished.insert(row)
                    continue
                }
                let start = row * pixelWidth + span.lowerBound
                guard coverage.withUnsafeBufferPointer({ Self.isFull($0, from: start, count: span.count) }),
                      clip?.withUnsafeBufferPointer({ Self.isFull($0, from: start, count: span.count) }) ?? true,
                      let x = Int(exactly: CGFloat(span.lowerBound) - left),
                      let y = Int(exactly: CGFloat(row) - top),
                      x >= 0, x <= width - span.count, y >= 0, y < height else { continue }
                let sourceX = flipX ? width - 1 - x : x
                let sourceY = flipY ? height - 1 - y : y
                let first = source.start + sourceY * source.stride + sourceX * source.components
                let input = buffer.baseAddress!.assumingMemoryBound(to: UInt8.self) + first
                let output = drawingStorage + row * drawingStride + span.lowerBound * pixelBytes
                if matching, let index = source.alpha,
                   (0..<span.count).allSatisfy({ input[$0 * 4 + index] == 255 }) {
                    output.copyMemory(from: input, byteCount: span.count * 4)
                } else {
                    let step = flipX ? -source.components : source.components
                    for column in 0..<span.count {
                        let pixel = input + column * step
                        let alpha = source.alpha.map { UInt32(pixel[$0]) } ?? 255
                        let red = UInt32(pixel[source.red])
                        let onto = output + column * pixelBytes
                        if pixelBytes != 4 {
                            let gray = source.straight ? (red * alpha + 127) / 255 : red
                            let destination = onto.assumingMemoryBound(to: UInt8.self)
                            destination[0] = UInt8(min(255, gray + UInt32(destination[0]) * (255 - alpha) / 255))
                            if grayAlpha {
                                destination[1] = UInt8(alpha + UInt32(destination[1]) * (255 - alpha) / 255)
                            }
                            continue
                        }
                        let green = UInt32(pixel[source.green]), blue = UInt32(pixel[source.blue])
                        let color = source.straight ? (SIMD3(red, green, blue) &* alpha &+ 127) / 255
                            : SIMD3(red, green, blue)
                        let word = color.x << shifts[0] | color.y << shifts[1] | color.z << shifts[2]
                            | alpha << alphaShift
                        let destination = onto.assumingMemoryBound(to: UInt32.self)
                        destination.pointee = alpha == 255 ? word : over(word, destination.pointee, alphaShift: alphaShift)
                    }
                }
                finished.insert(row)
            }
            return finished
        }
    }
}
