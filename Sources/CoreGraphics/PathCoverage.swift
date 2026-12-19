// SPDX-License-Identifier: Apache-2.0

internal import CNashiFreeType
internal import NashiRuntime

// The FreeType outline rasterizer chosen in ADR-0252. Coordinates are in
// device space, with the bottom row corresponding to y = 0.
extension PathCore {
    func coverage(width: Int, height: Int, rule: CGPathFillRule) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: width * height)
        guard !elements.isEmpty else { return result }
        var points: [CGPoint] = []
        var tags: [CChar] = []
        var contours: [Int16] = []
        var start: CGPoint?
        var closed = false
        func finish() {
            if let index = Int16(exactly: points.count - 1),
               index >= 0, contours.last != index { contours.append(index) }
        }
        func append(_ point: CGPoint, tag: CChar = 1) {
            points.append(point)
            tags.append(tag)
        }
        for element in elements {
            switch element {
            case .move(let point):
                finish()
                start = point
                closed = false
                append(point)
            case .close:
                finish()
                closed = true
            default:
                guard let start else { continue }
                if closed { append(start); closed = false }
                switch element {
                case .line(let point): append(point)
                case .quad(let control, let end): append(control, tag: 0); append(end)
                case .cubic(let a, let b, let end): append(a, tag: 2); append(b, tag: 2); append(end)
                default: break
                }
            }
        }
        finish()
        guard !points.isEmpty, let count = Int16(exactly: points.count),
              let contourCount = Int16(exactly: contours.count) else {
            nashiUnimplemented("CGContext path rasterization")
        }
        var library: FT_Library?
        guard FT_Init_FreeType(&library) == 0, let library else {
            nashiUnimplemented("CGContext path rasterization")
        }
        defer { FT_Done_FreeType(library) }
        // Tile to keep the rasterizer's scan coordinates within signed spans.
        let tileSize = 16_384
        for bottom in stride(from: 0, to: height, by: tileSize) {
            for left in stride(from: 0, to: width, by: tileSize) {
                let w = min(tileSize, width - left), h = min(tileSize, height - bottom)
                var vectors: [FT_Vector] = []
                for point in points {
                    guard let x = Int(exactly: ((point.x - CGFloat(left)) * 64).rounded()),
                          let y = Int(exactly: ((point.y - CGFloat(bottom)) * 64).rounded()) else {
                        return result
                    }
                    vectors.append(FT_Vector(x: x, y: y))
                }
                var tile = [UInt8](repeating: 0, count: w * h)
                let error = vectors.withUnsafeMutableBufferPointer { vertices in
                    tags.withUnsafeMutableBufferPointer { curveTags in
                        contours.withUnsafeMutableBufferPointer { ends in
                            tile.withUnsafeMutableBufferPointer { bytes in
                                var outline = FT_Outline(n_contours: contourCount, n_points: count,
                                    points: vertices.baseAddress, tags: curveTags.baseAddress,
                                    contours: ends.baseAddress, flags: rule == .evenOdd ? 2 : 0)
                                var bitmap = FT_Bitmap(rows: UInt32(h), width: UInt32(w), pitch: Int32(w),
                                    buffer: bytes.baseAddress, num_grays: 256, pixel_mode: 2,
                                    palette_mode: 0, palette: nil)
                                return FT_Outline_Get_Bitmap(library, &outline, &bitmap)
                            }
                        }
                    }
                }
                guard error == 0 else { nashiUnimplemented("CGContext path rasterization") }
                for row in 0..<h {
                    let offset = (height - bottom - h + row) * width + left
                    result.replaceSubrange(offset..<(offset + w), with: tile[(row * w)..<((row + 1) * w)])
                }
            }
        }
        return result
    }
}
