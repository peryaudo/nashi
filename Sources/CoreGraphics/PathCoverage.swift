// SPDX-License-Identifier: Apache-2.0

internal import CNashiFreeType
import Glibc
internal import NashiRuntime
internal import Synchronization

/// Supersampled tiles by all that was given to FreeType for them, so that the same outline at the same
/// place in a tile, as the glyphs of a line drawn again are, is not rasterized again.
private struct KeptTiles {
    private var tiles: [[Int]: [UInt8]] = [:]
    private var bytes = 0
    private(set) var made = 0
    private static let limit = 32 << 20
    // A tile of a longer outline is not kept: few would fill the store.
    private static let largest = 64 << 10

    subscript(key: [Int]) -> [UInt8]? { tiles[key] }

    mutating func keep(_ tile: [UInt8], for key: [Int]) {
        made += 1
        let size = key.count * MemoryLayout<Int>.stride + tile.count
        guard size <= Self.largest, tiles[key] == nil else { return }
        if bytes + size > Self.limit { (tiles, bytes) = ([:], 0) }
        tiles[key] = tile
        bytes += size
    }
}

private let keptTiles = Mutex(KeptTiles())

/// How many supersampled tiles have been rasterized, for the tests of what is kept.
package var nashiRasterizedTiles: Int { keptTiles.withLock { $0.made } }

// The FreeType outline rasterizer chosen in ADR-0253. Coordinates are in
// device space, with the bottom row corresponding to y = 0.
extension PathCore {
    private func outline() -> (points: [CGPoint], tags: [CChar], contours: [Int]) {
        var points: [CGPoint] = []
        var tags: [CChar] = []
        var contours: [Int] = []
        var start: CGPoint?
        var closed = false
        func finish() {
            let index = points.count - 1
            if index >= 0, contours.last != index { contours.append(index) }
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

    // Curves as the chords the simulator's edge coverage measures (CurveCoverage
    // memo, R1 and R2): a cubic in device space is halved until neither second
    // difference of its control points exceeds 1/16 in x or y.
    private func chorded(near region: CGRect) -> PathCore {
        var result = PathCore()
        var current = CGPoint.zero
        var start = CGPoint.zero
        for element in elements {
            switch element {
            case .move(let point):
                start = point
                current = point
                result.elements.append(element)
            case .close:
                current = start
                result.elements.append(element)
            case .line(let end):
                current = end
                result.elements.append(element)
            case .quad(let control, let end):
                // The same curve as a cubic, so that one rule cuts both.
                func toward(_ from: CGPoint) -> CGPoint {
                    CGPoint(x: from.x / 3 + control.x * (2 / 3), y: from.y / 3 + control.y * (2 / 3))
                }
                Self.appendChords([current, toward(current), toward(end), end], near: region, to: &result)
                current = end
            case .cubic(let a, let b, let end):
                Self.appendChords([current, a, b, end], near: region, to: &result)
                current = end
            }
        }
        return result
    }

    private static func appendChords(_ points: [CGPoint], near region: CGRect, to path: inout PathCore) {
        func isFlat(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
            abs(a.x - 2 * b.x + c.x) <= 1 / 16 && abs(a.y - 2 * b.y + c.y) <= 1 / 16
        }
        // A part wholly to one side of the region winds round it as its chord does.
        if points.allSatisfy({ $0.x < region.minX }) || points.allSatisfy({ $0.x > region.maxX }) ||
            points.allSatisfy({ $0.y < region.minY }) || points.allSatisfy({ $0.y > region.maxY }) ||
            (isFlat(points[0], points[1], points[2]) && isFlat(points[1], points[2], points[3])) {
            path.elements.append(.line(points[3]))
            return
        }
        let (left, right) = Bezier(points: points).split(at: 0.5)
        for part in [left, right] {
            // Stop if halving can no longer change floating-point coordinates.
            if part.points == points { path.elements.append(.line(part.points[3])) }
            else { appendChords(part.points, near: region, to: &path) }
        }
    }

    // The sides of a chorded shape as filling closes them.
    private var sides: [(a: CGPoint, b: CGPoint)] {
        flattened(tolerance: 1).flatMap { polyline -> [(a: CGPoint, b: CGPoint)] in
            guard let last = polyline.points.last else { return [] }
            return zip([last] + polyline.points.dropLast(), polyline.points).map { (a: $0, b: $1) }
        }
    }

    // The coverage of a tile that no side enters, or nil when one may.
    private static func uniformCoverage(of sides: [(a: CGPoint, b: CGPoint)], in tile: CGRect,
                                        rule: CGPathFillRule) -> UInt8? {
        let x = tile.midX, y = tile.midY
        var winding = 0
        for (a, b) in sides {
            if max(a.x, b.x) > tile.minX && min(a.x, b.x) < tile.maxX &&
                max(a.y, b.y) > tile.minY && min(a.y, b.y) < tile.maxY { return nil }
            if (a.y <= y) != (b.y <= y) && a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x) > x {
                winding += b.y > a.y ? 1 : -1
            }
        }
        return (rule == .evenOdd ? winding % 2 != 0 : winding != 0) ? 255 : 0
    }

    // The box of each contour's points, control points among them.
    private static func contourBounds(_ outline: (points: [CGPoint], tags: [CChar], contours: [Int])) -> [CGRect] {
        var first = 0
        return outline.contours.map { last in
            var low = outline.points[first], high = low
            for point in outline.points[first...last] {
                low = CGPoint(x: min(low.x, point.x), y: min(low.y, point.y))
                high = CGPoint(x: max(high.x, point.x), y: max(high.y, point.y))
            }
            first = last + 1
            return CGRect(x: low.x, y: low.y, width: high.x - low.x, height: high.y - low.y)
        }
    }

    // The contours that can cover a pixel of the region. A closed contour that lies wholly beside it
    // winds round none of its points, so a tile is rendered without the rest of a long line of text.
    private static func contours(of outline: (points: [CGPoint], tags: [CChar], contours: [Int]), bounds: [CGRect],
                                 reaching region: CGRect) -> (points: [CGPoint], tags: [CChar], contours: [Int]) {
        func reaches(_ box: CGRect) -> Bool {
            box.minX <= region.maxX && box.maxX >= region.minX && box.minY <= region.maxY && box.maxY >= region.minY
        }
        if bounds.allSatisfy(reaches) { return outline }
        var result: (points: [CGPoint], tags: [CChar], contours: [Int]) = ([], [], [])
        var first = 0
        for (box, last) in zip(bounds, outline.contours) {
            if reaches(box) {
                result.points += outline.points[first...last]
                result.tags += outline.tags[first...last]
                result.contours.append(result.points.count - 1)
            }
            first = last + 1
        }
        return result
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

    // Single rectangular contours have separable axis coverage (EdgeCoverage U2–U5).
    // Clips use the direct rectangle rule (U17).
    func rectangularCoverage(width: Int, height: Int, pathFill: Bool, antialias: Bool) -> [UInt8]? {
        let contour = outline()
        guard contour.contours.count == 1, contour.tags.allSatisfy({ $0 == 1 }) else { return nil }
        var vertices: [CGPoint] = []
        for point in contour.points where vertices.last != point { vertices.append(point) }
        if vertices.first == vertices.last { vertices.removeLast() }
        guard vertices.count >= 4 else { return nil }
        let corners = vertices.indices.compactMap { index -> CGPoint? in
            let a = vertices[(index + vertices.count - 1) % vertices.count]
            let b = vertices[index]
            let c = vertices[(index + 1) % vertices.count]
            if a.x == b.x && b.x == c.x && b.y >= min(a.y, c.y) && b.y <= max(a.y, c.y) { return nil }
            if a.y == b.y && b.y == c.y && b.x >= min(a.x, c.x) && b.x <= max(a.x, c.x) { return nil }
            return b
        }
        guard corners.count == 4 else { return nil }
        let a = corners[0], b = corners[1], c = corners[2], d = corners[3]
        guard (a.x == b.x && b.y == c.y && c.x == d.x && d.y == a.y) ||
              (a.y == b.y && b.x == c.x && c.y == d.y && d.x == a.x) else { return nil }
        func axis(_ a: CGFloat, _ b: CGFloat, count: Int) -> [UInt8] {
            let low = max(0, min(a, b)), high = min(CGFloat(count), max(a, b))
            guard low < high else { return [UInt8](repeating: 0, count: count) }
            let l = pathFill ? low : (low * 256).rounded() / 256
            let h = pathFill ? high : (high * 256).rounded() / 256
            return (0..<count).map { i in
                let x = CGFloat(i)
                if !antialias { return low < x + 1 && high > x ? 255 : 0 }
                let overlap = min(h, x + 1) - max(l, x)
                guard overlap > 0 else { return 0 }
                if !pathFill { return UInt8((overlap * 255).rounded(.down)) }
                let lower = l > x ? Int(((l - x) * 256).rounded(.down)) : 0
                let upper = h < x + 1 ? Int(((h - x) * 256).rounded(.down)) : 255
                return UInt8(clamping: upper - lower)
            }
        }
        let xs = axis(a.x, c.x, count: width), ys = axis(a.y, c.y, count: height)
        // Only the pixels the rectangle reaches are computed: a small clip costs little in a large bitmap.
        var result = [UInt8](repeating: 0, count: width * height)
        guard let left = xs.firstIndex(where: { $0 != 0 }), let right = xs.lastIndex(where: { $0 != 0 }) else { return result }
        xs.withUnsafeBufferPointer { columns in
            result.withUnsafeMutableBufferPointer { pixels in
                for (y, rowCoverage) in ys.enumerated() where rowCoverage != 0 {
                    let offset = (height - 1 - y) * width
                    if rowCoverage == 255 {
                        (pixels.baseAddress! + offset + left).update(from: columns.baseAddress! + left,
                                                                    count: right - left + 1)
                    } else {
                        for x in left...right { pixels[offset + x] = UInt8(Int(columns[x]) * Int(rowCoverage) / 255) }
                    }
                }
            }
        }
        return result
    }

    // `area` is the covered area in 256ths, rounded down, of a curved contour.
    enum ScanQuantization { case nearest, truncate, fixedPoint, area }

    private struct ScanEdge: Hashable {
        let x0: Int
        let y0: Int
        let x1: Int
        let y1: Int
    }

    // A tile with more vertices than FT_Outline can represent may still have
    // every contour crossing the same pixel. Sweep the clipped linear edges
    // together in that case, maintaining signed winding before assigning any
    // coverage. Splitting the contours into independent alpha masks would
    // lose both cancellation and even-odd parity.
    private func denseCoverage(left: Int, bottom: Int, width: Int, height: Int,
                               rule: CGPathFillRule, quantization: ScanQuantization, units: Int) -> [UInt8] {
        var edges: [ScanEdge: Int] = [:]
        for polyline in flattened(tolerance: 1 / CGFloat(units)) {
            let vertices = polyline.points.map {
                (x: Int((($0.x - CGFloat(left)) * CGFloat(units)).rounded()),
                 y: Int((($0.y - CGFloat(bottom)) * CGFloat(units)).rounded()))
            }
            guard var a = vertices.last else { continue }
            for b in vertices {
                if a.y != b.y {
                    let upward = a.y < b.y
                    let low = upward ? a : b, high = upward ? b : a
                    let edge = ScanEdge(x0: low.x, y0: low.y, x1: high.x, y1: high.y)
                    edges[edge, default: 0] += upward ? 1 : -1
                }
                a = b
            }
        }
        var starts: [Int: [ScanEdge]] = [:]
        var ends: [Int: [ScanEdge]] = [:]
        for (edge, winding) in edges where winding != 0 {
            let first = max(0, edge.y0), last = min(height * units, edge.y1)
            if first < last {
                starts[first, default: []].append(edge)
                ends[last, default: []].append(edge)
            }
        }
        var active: Set<ScanEdge> = []
        var bitmap = [UInt8](repeating: 0, count: width * height)
        for row in 0..<height {
            var area = [Double](repeating: 0, count: width)
            var difference = [Double](repeating: 0, count: width + 1)
            for subrow in (row * units)..<((row + 1) * units) {
                for edge in ends[subrow] ?? [] { active.remove(edge) }
                for edge in starts[subrow] ?? [] { active.insert(edge) }
                let y = Double(subrow) + 0.5
                let crossings = active.map { edge in
                    let x = Double(edge.x0) + (y - Double(edge.y0)) * Double(edge.x1 - edge.x0) / Double(edge.y1 - edge.y0)
                    return (x: x, winding: edges[edge]!)
                }.sorted { $0.x < $1.x }
                var winding = 0
                var previous = 0.0
                for crossing in crossings {
                    if rule == .evenOdd ? winding % 2 != 0 : winding != 0 {
                        let low = max(0, previous), high = min(Double(width * units), crossing.x)
                        if low < high {
                            let first = Int(low / Double(units))
                            let last = min(width - 1, Int(high / Double(units)))
                            if first == last {
                                area[first] += high - low
                            } else {
                                area[first] += Double((first + 1) * units) - low
                                area[last] += high - Double(last * units)
                                difference[first + 1] += Double(units)
                                difference[last] -= Double(units)
                            }
                        }
                    }
                    winding += crossing.winding
                    previous = crossing.x
                }
            }
            var fullArea = 0.0
            for column in 0..<width {
                fullArea += difference[column]
                let fraction = (area[column] + fullArea) / Double(units * units)
                let byte: Double
                switch quantization {
                case .nearest: byte = (fraction * 255).rounded()
                case .truncate: byte = (fraction * 255).rounded(.down)
                case .fixedPoint: byte = (fraction * 256).rounded()
                case .area: byte = (fraction * 256).rounded(.down)
                }
                bitmap[(height - row - 1) * width + column] = UInt8(clamping: Int(byte))
            }
        }
        return bitmap
    }

    // Accumulate FreeType's constant-coverage spans directly at device
    // resolution. A span contributes partial sums at its two ends and a
    // range increment for the complete device pixels between them.
    private struct SpanCoverage {
        let width: Int
        let height: Int
        let scale: Int
        let floorsArea: Bool
        var partial: [Int]
        var difference: [Int]

        init(width: Int, height: Int, scale: Int, floorsArea: Bool) {
            self.floorsArea = floorsArea
            self.width = width
            self.height = height
            self.scale = scale
            partial = [Int](repeating: 0, count: width * height)
            difference = [Int](repeating: 0, count: (width + 1) * height)
        }

        mutating func add(_ other: SpanCoverage) {
            for index in partial.indices { partial[index] += other.partial[index] }
            for index in difference.indices { difference[index] += other.difference[index] }
        }

        mutating func add(y: Int, spans: UnsafeBufferPointer<FT_Span>) {
            // The clipped spans start at nonnegative coordinates and the scale is a power of two.
            let shift = scale.trailingZeroBitCount
            let row = height - 1 - (y >> shift)
            let offset = row * width
            let differenceOffset = row * (width + 1)
            let scale = scale, floorsArea = floorsArea
            partial.withUnsafeMutableBufferPointer { partial in
            difference.withUnsafeMutableBufferPointer { difference in
            for span in spans {
                let start = Int(span.x), end = start + Int(span.len)
                guard start < end else { continue }
                let first = start >> shift, last = (end - 1) >> shift
                // FreeType rounds a sample's area down to 256ths and stops at 255.
                // For a floored average, count twice the middle of that step.
                var coverage = Int(span.coverage)
                if floorsArea { coverage = coverage == 255 ? 512 : 2 * coverage + 1 }
                if first == last {
                    partial[offset + first] += coverage * (end - start)
                } else {
                    partial[offset + first] += coverage * ((first + 1) * scale - start)
                    partial[offset + last] += coverage * (end - last * scale)
                    difference[differenceOffset + first + 1] += coverage * scale
                    difference[differenceOffset + last] -= coverage * scale
                }
            }
            }
            }
        }

        func bitmap() -> [UInt8] {
            var result = [UInt8](repeating: 0, count: width * height)
            // The scales are powers of two, and the sums are not negative: a shift divides them.
            let samples = scale * scale, shift = samples.trailingZeroBitCount
            result.withUnsafeMutableBufferPointer { result in
                partial.withUnsafeBufferPointer { partial in
                    difference.withUnsafeBufferPointer { difference in
                        for row in 0..<height {
                            var full = 0
                            for column in 0..<width {
                                full += difference[row * (width + 1) + column]
                                let offset = row * width + column
                                let sum = partial[offset] + full
                                result[offset] = UInt8(floorsArea ? min(255, sum >> (shift + 1)) : (sum + samples / 2) >> shift)
                            }
                        }
                    }
                }
            }
            return result
        }
    }

    private static func supersampledCoverage(library: FT_Library, outline: inout FT_Outline,
                                             width: Int, height: Int, scale: Int, floorsArea: Bool) -> [UInt8] {
        var coverage = SpanCoverage(width: width, height: height, scale: scale, floorsArea: floorsArea)
        // FreeType's cell pool overflows where many edges cross a scanline. Such a box is rendered in halves.
        var boxes = [FT_BBox(xMin: 0, yMin: 0, xMax: width * scale, yMax: height * scale)]
        var split = false
        while let box = boxes.popLast() {
            var part = SpanCoverage(width: width, height: height, scale: scale, floorsArea: floorsArea)
            let error = withUnsafeMutablePointer(to: &part) { accumulator in
                var params = FT_Raster_Params()
                params.flags = FT_RASTER_FLAG_AA | FT_RASTER_FLAG_DIRECT | FT_RASTER_FLAG_CLIP
                params.clip_box = box
                params.user = UnsafeMutableRawPointer(accumulator)
                params.gray_spans = { y, count, spans, user in
                    guard let spans, let user else { return }
                    let accumulator = user.assumingMemoryBound(to: SpanCoverage.self)
                    accumulator.pointee.add(y: Int(y), spans: UnsafeBufferPointer(start: spans, count: Int(count)))
                }
                return FT_Outline_Render(library, &outline, &params)
            }
            let columns = box.xMax - box.xMin, rows = box.yMax - box.yMin
            if error == 0 {
                if split { coverage.add(part) } else { coverage = part }
            } else if error == 0x62 && max(columns, rows) > 1 { // FT_Err_Raster_Overflow
                var low = box, high = box
                if columns >= rows {
                    low.xMax = box.xMin + columns / 2
                    high.xMin = low.xMax
                } else {
                    low.yMax = box.yMin + rows / 2
                    high.yMin = low.yMax
                }
                boxes += [low, high]
                split = true
            } else {
                nashiUnimplemented("CGContext path rasterization")
            }
        }
        return coverage.bitmap()
    }

    func coverage(width: Int, height: Int, rule: CGPathFillRule, quantization: ScanQuantization? = nil) -> [UInt8] {
        // Only a curve's coverage costs enough to keep.
        let curved = elements.contains { element in
            switch element {
            case .quad, .cubic: true
            case .move, .line, .close: false
            }
        }
        guard curved, quantization == nil else {
            return renderedCoverage(width: width, height: height, rule: rule, quantization: quantization)
        }
        return CoverageKept.coverage(for: .init(elements: elements, width: width, height: height, rule: rule)) {
            renderedCoverage(width: width, height: height, rule: rule, quantization: nil)
        }
    }

    private func renderedCoverage(width: Int, height: Int, rule: CGPathFillRule, quantization: ScanQuantization?) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: width * height)
        guard !elements.isEmpty else { return result }
        var shape = self
        var original = outline()
        guard !original.points.isEmpty else { return result }
        let curved = quantization == nil && original.tags.contains { $0 != 1 }
        if curved {
            shape = chorded(near: CGRect(x: -1, y: -1, width: width + 2, height: height + 2))
            original = shape.outline()
        }
        var library: FT_Library?
        guard FT_Init_FreeType(&library) == 0, let library else {
            nashiUnimplemented("CGContext path rasterization")
        }
        defer { FT_Done_FreeType(library) }
        // Edges need finer device coordinates than FreeType's native 26.6 grid
        // to reproduce the area coverage observed. Render on a finer grid and
        // average its coverage back to device pixels. Keep the raster tiles
        // bounded independently of this scale.
        // A floored area needs the finer grid: an error of 1/1024 pixel in a
        // chord's end can already move it across a whole 256th.
        let scale = quantization != nil ? 1 : curved ? 64 : 16
        let units = 64 * scale
        let tileSize = scale == 1 ? 16_384 : curved ? 32 : 128
        var leftmost = 0, rightmost = width, bottommost = 0, topmost = height
        if scale > 1 {
            // Clamp extrema before converting to Int, even for paths with
            // coordinates much larger than the viewport.
            let minX = original.points.map(\.x).min()!
            let maxX = original.points.map(\.x).max()!
            let minY = original.points.map(\.y).min()!
            let maxY = original.points.map(\.y).max()!
            leftmost = Int(max(0, min(CGFloat(width), minX.rounded(.down))))
            rightmost = Int(max(0, min(CGFloat(width), maxX.rounded(.up))))
            bottommost = Int(max(0, min(CGFloat(height), minY.rounded(.down))))
            topmost = Int(max(0, min(CGFloat(height), maxY.rounded(.up))))
        }
        let contourBounds = Self.contourBounds(original)
        // A curved shape's fine grid is rendered only where its outline runs.
        let outlineSides = curved ? shape.sides : []
        for bottom in stride(from: bottommost, to: topmost, by: tileSize) {
            for left in stride(from: leftmost, to: rightmost, by: tileSize) {
                let w = min(tileSize, rightmost - left), h = min(tileSize, topmost - bottom)
                if curved, let value = Self.uniformCoverage(of: outlineSides,
                                                            in: CGRect(x: left, y: bottom, width: w, height: h), rule: rule) {
                    if value != 0 {
                        result.withUnsafeMutableBytes { bytes in
                            for row in 0..<h {
                                let offset = (height - bottom - h + row) * width + left
                                memset(bytes.baseAddress! + offset, Int32(value), w)
                            }
                        }
                    }
                    continue
                }
                // Each coordinate and the total extent must fit the rasterizer's
                // signed range, even for paths originating far from this tile.
                let safeRadius = CGFloat(0x1000000 / (2 * units) - 1)
                let direct = quantization == nil && original.points.count <= Int(Int16.max) && original.points.allSatisfy {
                    abs($0.x - CGFloat(left)) <= safeRadius && abs($0.y - CGFloat(bottom)) <= safeRadius
                }
                let region = CGRect(x: left - 1, y: bottom - 1, width: w + 2, height: h + 2)
                let clippedPath = direct ? shape : shape.clippedForRaster(in: region)
                let clipped = direct ? Self.contours(of: original, bounds: contourBounds, reaching: region)
                    : clippedPath.outline()
                let points = clipped.points
                guard !points.isEmpty else { continue }
                var tile: [UInt8]
                if quantization == nil, let count = Int16(exactly: points.count), let contourCount = Int16(exactly: clipped.contours.count) {
                    var tags = clipped.tags
                    var contours = clipped.contours.map { Int16($0) }
                    var vectors = points.map { point in
                        FT_Vector(x: Int(((point.x - CGFloat(left)) * CGFloat(units)).rounded()),
                                  y: Int(((point.y - CGFloat(bottom)) * CGFloat(units)).rounded()))
                    }
                    tile = vectors.withUnsafeMutableBufferPointer { vertices in
                        tags.withUnsafeMutableBufferPointer { curveTags in
                            contours.withUnsafeMutableBufferPointer { ends in
                                var outline = FT_Outline(n_contours: contourCount, n_points: count,
                                    points: vertices.baseAddress, tags: curveTags.baseAddress,
                                    contours: ends.baseAddress, flags: rule == .evenOdd ? 2 : 0)
                                if scale > 1 {
                                    var key = [w, h, scale, Int(outline.flags), curved ? 1 : 0, clipped.contours.count]
                                    key += clipped.contours
                                    key += clipped.tags.map { Int($0) }
                                    for vertex in vertices { key += [Int(vertex.x), Int(vertex.y)] }
                                    if let kept = keptTiles.withLock({ $0[key] }) { return kept }
                                    let made = Self.supersampledCoverage(library: library, outline: &outline,
                                                                         width: w, height: h, scale: scale,
                                                                         floorsArea: curved)
                                    keptTiles.withLock { $0.keep(made, for: key) }
                                    return made
                                }
                                var raster = [UInt8](repeating: 0, count: w * h)
                                let error = raster.withUnsafeMutableBufferPointer { bytes in
                                    var bitmap = FT_Bitmap(rows: UInt32(h), width: UInt32(w), pitch: Int32(w),
                                        buffer: bytes.baseAddress, num_grays: 256, pixel_mode: 2,
                                        palette_mode: 0, palette: nil)
                                    return FT_Outline_Get_Bitmap(library, &outline, &bitmap)
                                }
                                guard error == 0 else { nashiUnimplemented("CGContext path rasterization") }
                                return raster
                            }
                        }
                    }
                } else {
                    tile = clippedPath.denseCoverage(left: left, bottom: bottom, width: w, height: h, rule: rule,
                                                     quantization: quantization ?? (curved ? .area : .nearest),
                                                     units: min(units, 1_024))
                }
                tile.withUnsafeBytes { source in
                    result.withUnsafeMutableBytes { target in
                        for row in 0..<h {
                            let offset = (height - bottom - h + row) * width + left
                            (target.baseAddress! + offset).copyMemory(from: source.baseAddress! + row * w, byteCount: w)
                        }
                    }
                }
            }
        }
        return result
    }

    /// The coverage of a curved shape from one rendering of its box on a grid an eighth of
    /// `coverage`'s: within a level of it along the edges, at a small part of its cost. Nil for a
    /// shape without curves, or one that reaches far past the bitmap.
    func coarseCoverage(width: Int, height: Int, rule: CGPathFillRule) -> [UInt8]? {
        guard outline().tags.contains(where: { $0 != 1 }) else { return nil }
        let chords = chorded(near: CGRect(x: -1, y: -1, width: width + 2, height: height + 2)).outline()
        let scale = 8, units = CGFloat(64 * scale)
        let limit = CGFloat(1 << 12)
        guard !chords.points.isEmpty, let count = Int16(exactly: chords.points.count),
              let contourCount = Int16(exactly: chords.contours.count),
              chords.points.allSatisfy({ abs($0.x) <= limit && abs($0.y) <= limit }) else { return nil }
        let left = Int(max(0, min(CGFloat(width), chords.points.map(\.x).min()!.rounded(.down))))
        let right = Int(max(0, min(CGFloat(width), chords.points.map(\.x).max()!.rounded(.up))))
        let bottom = Int(max(0, min(CGFloat(height), chords.points.map(\.y).min()!.rounded(.down))))
        let top = Int(max(0, min(CGFloat(height), chords.points.map(\.y).max()!.rounded(.up))))
        var result = [UInt8](repeating: 0, count: width * height)
        let (columns, rows) = (right - left, top - bottom)
        guard columns > 0, rows > 0 else { return result }
        var library: FT_Library?
        guard FT_Init_FreeType(&library) == 0, let library else {
            nashiUnimplemented("CGContext path rasterization")
        }
        defer { FT_Done_FreeType(library) }
        var tags = chords.tags
        var contours = chords.contours.map { Int16($0) }
        var vectors = chords.points.map { point in
            FT_Vector(x: Int(((point.x - CGFloat(left)) * units).rounded()),
                      y: Int(((point.y - CGFloat(bottom)) * units).rounded()))
        }
        let box = vectors.withUnsafeMutableBufferPointer { vertices in
            tags.withUnsafeMutableBufferPointer { curveTags in
                contours.withUnsafeMutableBufferPointer { ends in
                    var outline = FT_Outline(n_contours: contourCount, n_points: count, points: vertices.baseAddress,
                        tags: curveTags.baseAddress, contours: ends.baseAddress, flags: rule == .evenOdd ? 2 : 0)
                    return Self.supersampledCoverage(library: library, outline: &outline, width: columns,
                                                     height: rows, scale: scale, floorsArea: true)
                }
            }
        }
        for row in 0..<rows {
            let offset = (height - top + row) * width + left
            result.replaceSubrange(offset..<(offset + columns), with: box[(row * columns)..<((row + 1) * columns)])
        }
        return result
    }

    /// The area of each pixel inside one curved contour that turns one way and winds once, such as an
    /// ellipse or a rounded rectangle, by adding up what each chord bounds: ADR-0381. Within a level
    /// of `coverage`, at a small part of its cost. Nil for any other shape.
    func convexCoverage(width: Int, height: Int) -> [UInt8]? {
        let original = outline()
        guard original.contours.count == 1, original.tags.contains(where: { $0 != 1 }) else { return nil }
        let chords = chorded(near: CGRect(x: -1, y: -1, width: width + 2, height: height + 2)).outline()
        var points: [CGPoint] = []
        for point in chords.points where points.last != point { points.append(point) }
        if points.count > 1 && points.first == points.last { points.removeLast() }
        let limit = CGFloat(1 << 20)
        guard chords.contours.count == 1, points.count > 2,
              points.allSatisfy({ abs($0.x) <= limit && abs($0.y) <= limit }) else { return nil }
        // One way round, and once: the turns have one sign, and the chords go across and back once.
        var turn: CGFloat = 0, changes = 0
        var heading = points.indices.reversed().lazy.map { index in
            points[(index + 1) % points.count].x - points[index].x
        }.first { $0 != 0 } ?? 0
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count], c = points[(index + 2) % points.count]
            let cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x)
            // A turn too small to tell from a straight line has no sign.
            if abs(cross) > 1e-9 {
                guard turn * cross >= 0 else { return nil }
                turn = cross
            }
            if (b.x - a.x) * heading < 0 {
                changes += 1
                heading = b.x - a.x
            }
        }
        guard changes <= 2 else { return nil }
        let left = Int(max(0, min(CGFloat(width), points.map(\.x).min()!.rounded(.down))))
        let right = Int(max(0, min(CGFloat(width), points.map(\.x).max()!.rounded(.up))))
        let bottom = Int(max(0, min(CGFloat(height), points.map(\.y).min()!.rounded(.down))))
        let top = Int(max(0, min(CGFloat(height), points.map(\.y).max()!.rounded(.up))))
        var result = [UInt8](repeating: 0, count: width * height)
        guard right > left, top > bottom else { return result }
        var area = AreaSums(columns: right - left, rows: top - bottom)
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count]
            area.add(from: (Double(a.x) - Double(left), Double(a.y) - Double(bottom)),
                     to: (Double(b.x) - Double(left), Double(b.y) - Double(bottom)))
        }
        area.cells.withUnsafeBufferPointer { cells in
            result.withUnsafeMutableBufferPointer { result in
                for row in 0..<area.rows {
                    var sum = 0.0
                    let offset = (height - 1 - bottom - row) * width + left, start = row * (area.columns + 2)
                    for column in 0..<area.columns {
                        sum += cells[start + column]
                        // The area in 256ths, rounded down, as `coverage` has it for a curve.
                        result[offset + column] = UInt8(truncatingIfNeeded: Int(min(255, abs(sum) * 256)))
                    }
                }
            }
        }
        return result
    }
}

/// For each cell the change, from the cell at its left, of the signed area that lies right of the chords.
private struct AreaSums {
    let columns, rows: Int
    var cells: [Double]

    init(columns: Int, rows: Int) {
        (self.columns, self.rows) = (columns, rows)
        cells = [Double](repeating: 0, count: (columns + 2) * rows)
    }

    /// A chord, cut where it leaves the columns: what is left of them bounds from their left edge.
    mutating func add(from a: (x: Double, y: Double), to b: (x: Double, y: Double)) {
        var cuts = [0.0, 1.0]
        for edge in [0, Double(columns)] where (a.x - edge) * (b.x - edge) < 0 {
            cuts.append((edge - a.x) / (b.x - a.x))
        }
        cuts.sort()
        func point(_ t: Double) -> (x: Double, y: Double) {
            (min(Double(columns), max(0, a.x + (b.x - a.x) * t)), a.y + (b.y - a.y) * t)
        }
        for (first, second) in zip(cuts, cuts.dropFirst()) { addInside(point(first), point(second)) }
    }

    private mutating func addInside(_ a: (x: Double, y: Double), _ b: (x: Double, y: Double)) {
        guard a.y != b.y else { return }
        let upward = a.y < b.y
        let low = upward ? a : b, high = upward ? b : a, sign = upward ? 1.0 : -1.0
        let slope = (high.x - low.x) / (high.y - low.y)
        var row = max(0, Int(low.y.rounded(.down)))
        while row < rows && Double(row) < high.y {
            let from = max(low.y, Double(row)), to = min(high.y, Double(row + 1))
            defer { row += 1 }
            guard to > from else { continue }
            let start = low.x + (from - low.y) * slope, end = low.x + (to - low.y) * slope
            // Within the row, from the left end to the right one, a column at a time.
            let near = max(0, min(start, end)), far = min(Double(columns), max(start, end))
            let height = (to - from) * sign
            var column = Int(near.rounded(.down))
            var x = near
            repeat {
                let next = min(far, Double(column + 1))
                let part = far > near ? height * (next - x) / (far - near) : height
                let middle = (x + next) / 2 - Double(column)
                let index = row * (columns + 2) + column
                cells[index] += part * (1 - middle)
                cells[index + 1] += part * middle
                x = next
                column += 1
            } while x < far
        }
    }
}
