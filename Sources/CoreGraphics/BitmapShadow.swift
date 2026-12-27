// SPDX-License-Identifier: Apache-2.0

// Shadows in a bitmap context: docs/spec/CoreGraphics/Shadows.md.
internal import NashiRuntime
import Glibc

extension CGContext {
    struct Shadow {
        // Whole device pixels, y up, whatever the CTM (U3, U24).
        var x: CGFloat
        var y: CGFloat
        // The pixels the blur reaches on each side (U20, M9).
        var radius: Int
        var color: Paint
    }

    // M13 measures blurs up to this one.
    private static let largestBlur: CGFloat = 1000

    public func setShadow(offset: CGSize, blur: CGFloat) {
        let black = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, CGFloat(1) / 3])!
        setShadow(offset: offset, blur: blur, color: black)
    }

    public func setShadow(offset: CGSize, blur: CGFloat, color: CGColor?) {
        let api = "CGContext.setShadow(offset:blur:color:)"
        guard let color, Self.clamp(color.alpha) > 0 else {
            state.shadow = nil
            return
        }
        // A shadow in the base space of a context of UIKit or of a layer is not observed.
        guard !hasOwnedBaseSpace else { nashiUnimplemented(api) }
        // U27: a non-finite offset keeps the earlier shadow, a non-finite blur removes it.
        guard offset.width.isFinite, offset.height.isFinite else { return }
        guard blur.isFinite else {
            state.shadow = nil
            return
        }
        guard blur <= Self.largestBlur else { nashiUnimplemented(api) }
        state.shadow = Shadow(x: offset.width.rounded(), y: offset.height.rounded(),
                              radius: blur < 0.5 ? 0 : Int(blur.rounded(.up)),
                              color: paint(color, api: api))
    }

    // The device rectangle from which a drawn object can reach the bitmap,
    // either itself or through its shadow.
    var castingBounds: CGRect {
        let bitmap = CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight)
        guard let shadow = state.shadow else { return bitmap }
        let reach = CGFloat(shadow.radius)
        return bitmap.union(bitmap.offsetBy(dx: -shadow.x, dy: -shadow.y).insetBy(dx: -reach, dy: -reach))
    }

    // Whether something within `bounds`, in device space, casts into the bitmap.
    private func casts(_ bounds: CGRect, _ shadow: Shadow) -> Bool {
        let reach = CGFloat(shadow.radius)
        let region = CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight)
            .insetBy(dx: -reach, dy: -reach)
        return bounds.offsetBy(dx: shadow.x, dy: shadow.y).intersects(region)
    }

    // The bitmap with a margin of the blur's reach on every side.
    private func shadowRegion(_ shadow: Shadow) -> (width: Int, height: Int) {
        (pixelWidth + 2 * shadow.radius, pixelHeight + 2 * shadow.radius)
    }

    func castShadow(of shape: PathCore, rule: CGPathFillRule, clear: Bool, pathFill: Bool,
                    alpha: CGFloat) {
        guard let shadow = state.shadow, casts(shape.finiteContours.controlBounds, shadow) else { return }
        let cost = NashiCostParts.begin(.paintShadows)
        defer { NashiCostParts.end(cost) }
        let region = shadowRegion(shadow)
        let margin = CGFloat(shadow.radius)
        let moved = shape.applying(CGAffineTransform(translationX: shadow.x + margin, y: shadow.y + margin))
        let mask = rasterCoverage(moved.finiteContours, rule: rule, pathFill: pathFill, size: region)
        var color = shadow.color
        color.alpha *= alpha
        compositeCoverage(blurred(mask, shadow), paint: color, clear: clear)
    }

    // An image casts by its alpha (U17), which a second bitmap of the region
    // receives at the shadow's place.
    func castImageShadow(of image: CGImage, in rect: CGRect, byTiling: Bool, forLayer: Bool,
                         sourceMap: LayerImageSourceMap?) {
        guard let shadow = state.shadow, byTiling || casts(rect.applying(deviceTransform), shadow) else { return }
        let cost = NashiCostParts.begin(.paintShadows)
        defer { NashiCostParts.end(cost) }
        let region = shadowRegion(shadow)
        guard let scratch = CGContext(data: nil, width: region.width, height: region.height,
                                      bitsPerComponent: 8, bytesPerRow: region.width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = scratch.data else {
            nashiUnimplemented("CGContext.setShadow(offset:blur:color:)")
        }
        let margin = CGFloat(shadow.radius)
        scratch.state.fill = state.fill
        scratch.state.shouldAntialias = state.shouldAntialias
        scratch.state.interpolationQuality = state.interpolationQuality
        scratch.state.transform = deviceTransform.concatenating(
            CGAffineTransform(translationX: shadow.x + margin, y: shadow.y + margin))
        scratch.drawImage(image, in: rect, byTiling: byTiling, forLayer: forLayer, sourceMap: sourceMap)
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let mask = (0..<region.width * region.height).map { bytes[$0 * 4 + 3] }
        compositeCoverage(blurred(mask, shadow), paint: shadow.color, clear: false)
    }

    // A transparency layer casts as one object by its alpha (D9).
    func castLayerShadow(of layer: UnsafeMutableRawPointer) {
        guard let shadow = state.shadow else { return }
        let cost = NashiCostParts.begin(.paintShadows)
        defer { NashiCostParts.end(cost) }
        let region = shadowRegion(shadow)
        guard abs(shadow.x) < CGFloat(region.width), abs(shadow.y) < CGFloat(region.height) else { return }
        let dx = Int(shadow.x) + shadow.radius, dy = shadow.radius - Int(shadow.y)
        let bytes = layer.assumingMemoryBound(to: UInt8.self)
        var mask = [UInt8](repeating: 0, count: region.width * region.height)
        for row in 0..<pixelHeight where (0..<region.height).contains(row + dy) {
            for x in 0..<pixelWidth where (0..<region.width).contains(x + dx) {
                mask[(row + dy) * region.width + x + dx] = bytes[(row * pixelWidth + x) * 4 + 3]
            }
        }
        compositeCoverage(blurred(mask, shadow), paint: shadow.color, clear: false)
    }

    // Filters the region's mask and keeps the bitmap's part: a Gaussian cut off
    // at the radius, its standard deviation half of it, in weights of 14 bits
    // rounded down, along x and then along y, each pass rounded to bytes.
    private func blurred(_ mask: [UInt8], _ shadow: Shadow) -> [UInt8] {
        let radius = shadow.radius
        if radius == 0 { return mask }
        let region = shadowRegion(shadow)
        let sigma = Double(radius) / 2
        let gaussian = (-radius...radius).map { exp(-Double($0 * $0) / (2 * sigma * sigma)) }
        let total = gaussian.reduce(0, +)
        let one = 1 << 14
        // sums[k] is the total of the first k weights.
        var sums = [0]
        for value in gaussian { sums.append(sums.last! + Int(value / total * Double(one))) }

        // Convolves a line run by run, writing the `output.count` values that
        // lie `radius` from its start.
        var runs: [(start: Int, end: Int, value: Int)] = []
        func convolve(count: Int, _ input: (Int) -> UInt8, _ output: inout [UInt8]) {
            runs.removeAll(keepingCapacity: true)
            var start = 0
            while start < count {
                let value = input(start)
                var end = start + 1
                while end < count && input(end) == value { end += 1 }
                if value != 0 { runs.append((start, end, Int(value))) }
                start = end
            }
            var first = 0
            for index in output.indices {
                // The window covers the inputs from `index` to `index + 2 * radius`.
                while first < runs.count && runs[first].end <= index { first += 1 }
                var value = 0
                var run = first
                while run < runs.count && runs[run].start <= index + 2 * radius {
                    let low = max(0, runs[run].start - index)
                    let high = min(2 * radius + 1, runs[run].end - index)
                    value += runs[run].value * (sums[high] - sums[low])
                    run += 1
                }
                output[index] = UInt8((value + one / 2) / one)
            }
        }

        var rows = [UInt8](repeating: 0, count: region.height * pixelWidth)
        var line = [UInt8](repeating: 0, count: pixelWidth)
        for row in 0..<region.height {
            convolve(count: region.width, { mask[row * region.width + $0] }, &line)
            rows.replaceSubrange(row * pixelWidth..<(row + 1) * pixelWidth, with: line)
        }
        var result = [UInt8](repeating: 0, count: pixelWidth * pixelHeight)
        var column = [UInt8](repeating: 0, count: pixelHeight)
        for x in 0..<pixelWidth {
            convolve(count: region.height, { rows[$0 * pixelWidth + x] }, &column)
            for row in 0..<pixelHeight { result[row * pixelWidth + x] = column[row] }
        }
        return result
    }
}
