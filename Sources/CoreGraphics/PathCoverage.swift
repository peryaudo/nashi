// SPDX-License-Identifier: Apache-2.0

internal import CNashiFreeType
internal import NashiRuntime

// The FreeType outline rasterizer chosen in ADR-0252. Coordinates are in
// device space, with the bottom row corresponding to y = 0.
extension PathCore {
    private func outline() -> (points: [CGPoint], tags: [CChar], contours: [Int16]) {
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
        return (points, tags, contours)
    }

    // FreeType's 26.6 outline bounding box is limited to 0x1000000 units.
    // Preserve native curves where they can be passed directly; otherwise
    // flatten around the tile and clip each closed contour to a rectangle.
    private func clippedForRaster(in region: CGRect) -> PathCore {
        var result = PathCore()
        for polyline in flattened(tolerance: 1 / 64, near: region) {
            var polygon = polyline.points
            polygon = Self.clipPolygon(polygon, axis: \.x, other: \.y, limit: region.minX, keepGreater: true)
            polygon = Self.clipPolygon(polygon, axis: \.x, other: \.y, limit: region.maxX, keepGreater: false)
            polygon = Self.clipPolygon(polygon, axis: \.y, other: \.x, limit: region.minY, keepGreater: true)
            polygon = Self.clipPolygon(polygon, axis: \.y, other: \.x, limit: region.maxY, keepGreater: false)
            guard let first = polygon.first else { continue }
            result.elements.append(.move(first))
            result.elements += polygon.dropFirst().map { .line($0) }
            result.elements.append(.close)
        }
        return result
    }

    // Sutherland–Hodgman clipping retains the oriented edges of each
    // contour; the new edges lie outside the raster tile.
    private static func clipPolygon(_ polygon: [CGPoint], axis: WritableKeyPath<CGPoint, CGFloat>,
                                    other: WritableKeyPath<CGPoint, CGFloat>, limit: CGFloat,
                                    keepGreater: Bool) -> [CGPoint] {
        guard var previous = polygon.last else { return [] }
        func inside(_ p: CGPoint) -> Bool {
            keepGreater ? p[keyPath: axis] >= limit : p[keyPath: axis] <= limit
        }
        var result: [CGPoint] = []
        for point in polygon {
            if inside(previous) != inside(point) {
                let a = previous[keyPath: axis], b = point[keyPath: axis]
                var intersection = CGPoint.zero
                intersection[keyPath: axis] = limit
                let u = previous[keyPath: other], v = point[keyPath: other]
                intersection[keyPath: other] = Self.intersectionCoordinate(a: a, b: b, u: u, v: v, limit: limit)
                result.append(intersection)
            }
            if inside(point) { result.append(point) }
            previous = point
        }
        return result
    }

    private static func intersectionCoordinate(a: CGFloat, b: CGFloat, u: CGFloat, v: CGFloat,
                                               limit: CGFloat) -> CGFloat {
        if u == v { return u }
        // Scale by powers of two so the line equation does not overflow and
        // its determinant retains precision. Computing a parameter near 1/2
        // would lose the small boundary displacement on enormous diagonals.
        let xScale = Double(sign: .plus, exponent: max(abs(Double(a)), abs(Double(b))).exponent, significand: 1)
        let yScale = Double(sign: .plus, exponent: max(abs(Double(u)), abs(Double(v))).exponent, significand: 1)
        let x1 = Double(a) / xScale, x2 = Double(b) / xScale
        let y1 = Double(u) / yScale, y2 = Double(v) / yScale
        let product = x1 * y2
        let determinant = (-product).addingProduct(x2, y1) + product.addingProduct(-x1, y2)
        let numerator = determinant.addingProduct(y2 - y1, Double(limit) / xScale)
        let value = CGFloat(numerator / (x2 - x1) * yScale)
        return min(max(value, min(u, v)), max(u, v))
    }

    func coverage(width: Int, height: Int, rule: CGPathFillRule) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: width * height)
        guard !elements.isEmpty else { return result }
        let original = outline()
        guard !original.points.isEmpty else { return result }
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
                // Each coordinate and the total extent must fit the rasterizer's
                // signed range, even for paths originating far from this tile.
                let safeRadius: CGFloat = 0x1000000 / 128 - 1
                let direct = original.points.allSatisfy {
                    abs($0.x - CGFloat(left)) <= safeRadius && abs($0.y - CGFloat(bottom)) <= safeRadius
                }
                let region = CGRect(x: left - 1, y: bottom - 1, width: w + 2, height: h + 2)
                let clipped = direct ? original : clippedForRaster(in: region).outline()
                let points = clipped.points
                var tags = clipped.tags
                var contours = clipped.contours
                guard !points.isEmpty else { continue }
                guard let count = Int16(exactly: points.count),
                      let contourCount = Int16(exactly: contours.count) else {
                    nashiUnimplemented("CGContext path rasterization")
                }
                var vectors = points.map { point in
                    FT_Vector(x: Int(((point.x - CGFloat(left)) * 64).rounded()),
                              y: Int(((point.y - CGFloat(bottom)) * 64).rounded()))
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
