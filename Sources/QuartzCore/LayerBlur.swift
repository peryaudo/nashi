// SPDX-License-Identifier: Apache-2.0

// SwiftUI's blur of a composed layer, in the pixels of the picture it is drawn into
// (docs/spec/SwiftUI/ViewBlur.md, "Drawing").
import Foundation
import CoreGraphics
internal import NashiRuntime

@_silgen_name("_NashiAddLayerBlur")
@usableFromInline
internal func nashiAddLayerBlur(_ layer: CALayer, _ radius: CGFloat, _ opaque: Bool, _ extent: CGRect?) {
    layer.nashiEffects.append(.blur(radius: radius, opaque: opaque, extent: extent))
}

@_silgen_name("_NashiRemoveLayerBlurs")
@usableFromInline
internal func nashiRemoveLayerBlurs(_ layer: CALayer) {
    layer.nashiEffects.removeAll {
        if case .blur = $0 { return true }
        return false
    }
}

/// A rectangle of whole device pixels, y up.
private struct Pixels {
    var x: Int, y: Int, width: Int, height: Int
    var rect: CGRect { CGRect(x: x, y: y, width: width, height: height) }
}

/// The samples the filter runs on along one axis: cells of `size` pixels from `start`, with
/// `padding` cells of nothing at each end.
private struct Cells {
    let start: Int, length: Int, size: Int, padding: Int, sigma: Double

    /// Wide blurs run on cells, at least four of them to the deviation; the averaging and the
    /// interpolation back are taken out of the deviation the filter adds.
    init(start: Int, length: Int, sigma: Double) {
        self.start = start
        self.length = length
        size = max(1, Int(sigma / 4))
        let own = size == 1 ? 0 : (Double(size * size - 1) / 12 + Double(size * size) / 6)
        self.sigma = (sigma * sigma - own).squareRoot() / Double(size)
        padding = nashiGaussianReach(sigma: self.sigma) + 1
    }

    var count: Int { (length + size - 1) / size + 2 * padding }

    /// The two cells a pixel lies between, and how far it is towards the second.
    func around(_ pixel: Int) -> (Int, Int, Float) {
        let position = size == 1 ? Double(pixel - start + padding)
            : (Double(pixel - start) + 0.5) / Double(size) - 0.5 + Double(padding)
        let low = position.rounded(.down)
        let first = Int(low)
        return (min(count - 1, max(0, first)), min(count - 1, max(0, first + 1)), Float(position - low))
    }
}

/// What makes a blur opaque: within the extent the color is taken at full alpha, and beyond it
/// nothing is.
private struct OpaqueCut {
    /// From device pixels to the extent's coordinates.
    let inverse: CGAffineTransform
    let extent: CGRect
    /// The layer's own opacity, which fades what has been made opaque.
    let opacity: Float

    func apply(_ pixel: inout SIMD4<Float>, at point: CGPoint) {
        // Less is what the arithmetic of the filter leaves where nothing is.
        if !extent.contains(point.applying(inverse)) { pixel = .zero }
        else if pixel.w > 0.001 { pixel *= 255 / pixel.w }
        pixel *= opacity
    }
}

extension CALayer {
    /// Draws what `render` draws, blurred by a Gaussian whose standard deviation is `radius`
    /// points. An infinite radius leaves nothing to see.
    func renderBlurred(radius: CGFloat, opaque: Bool, extent: CGRect, in ctx: CGContext,
                       _ render: (CGContext) -> Void) {
        let transform = ctx.nashiDeviceTransform
        let visible = ctx.boundingBoxOfClipPath.applying(transform)
        guard radius.isFinite, !visible.isEmpty else { return }
        // Past a million pixels nothing of a picture's content is left to see.
        func deviation(_ x: CGFloat, _ y: CGFloat) -> Double { min(1e6, Double(radius * hypot(x, y))) }
        let sigmaX = deviation(transform.a, transform.c), sigmaY = deviation(transform.b, transform.d)
        let clip = pixels(visible.integral)
        // Content beyond the picture that can reach into it, as far as the picture's own size.
        let margin = min(max(clip.width, clip.height),
                         max(nashiGaussianReach(sigma: sigmaX), nashiGaussianReach(sigma: sigmaY)))
        var reachable = CGRect(x: clip.x - margin, y: clip.y - margin,
                               width: clip.width + 2 * margin, height: clip.height + 2 * margin)
        // A turn or a scale of the layer does not take the extent of an opaque blur with it: it
        // lies where the layer would draw without (ViewBlur `rotation_inside_and_around`).
        let turn = affineTransform()
        let flat = turn.isIdentity || turn.a * turn.d - turn.b * turn.c == 0 ? transform
            : CGAffineTransform(translationX: -anchor.x, y: -anchor.y).concatenating(turn.inverted())
                .concatenating(CGAffineTransform(translationX: anchor.x, y: anchor.y)).concatenating(transform)
        // An opaque blur takes nothing from beyond its extent.
        if opaque { reachable = reachable.intersection(extent.applying(flat).integral) }
        guard !reachable.isEmpty else { return }
        let area = pixels(reachable)
        let source = bitmap(area)
        source.nashiPicturesScreen = ctx.nashiPicturesScreen
        source.translateBy(x: CGFloat(-area.x), y: CGFloat(-area.y))
        let unfaded = nashiUnfaded
        if opaque {
            source.concatenate(flat)
            source.clip(to: extent)
            source.concatenate(flat.inverted())
        }
        source.concatenate(transform)
        if opaque {
            nashiUnfaded = true
        }
        render(source)
        nashiUnfaded = unfaded
        let bytes = source.data!.assumingMemoryBound(to: UInt8.self)
        let rowBytes = source.bytesPerRow

        // What was drawn, in the source's columns and rows from the top.
        var left = area.width, right = 0, top = area.height, bottom = 0
        let nothing = [UInt8](repeating: 0, count: area.width * 4)
        for row in 0..<area.height where memcmp(bytes + row * rowBytes, nothing, area.width * 4) != 0 {
            let line = bytes + row * rowBytes
            var first = 0, last = area.width - 1
            while first < last && line[first * 4 + 3] == 0 { first += 1 }
            while last > first && line[last * 4 + 3] == 0 { last -= 1 }
            (left, right) = (min(left, first), max(right, last + 1))
            (top, bottom) = (min(top, row), max(bottom, row + 1))
        }
        guard left < right, top < bottom else { return }
        let across = Cells(start: left, length: right - left, sigma: sigmaX)
        let down = Cells(start: top, length: bottom - top, sigma: sigmaY)

        var samples = [Float](repeating: 0, count: across.count * down.count * 4)
        samples.withUnsafeMutableBufferPointer { samples in
            var row = top
            while row < bottom {
                let cell = (row - top) / down.size
                var target = samples.baseAddress! + (cell + down.padding) * across.count * 4 + across.padding * 4
                var source = bytes + row * rowBytes + left * 4
                var column = left
                while column < right {
                    let columns = min(across.size, right - column)
                    // A last cell that is cut short holds nothing past the content.
                    let weight = 1 / Float(down.size * across.size)
                    var taken = 0
                    while taken < columns {
                        target[0] += weight * Float(source[0])
                        target[1] += weight * Float(source[1])
                        target[2] += weight * Float(source[2])
                        target[3] += weight * Float(source[3])
                        source += 4
                        taken += 1
                    }
                    target += 4
                    column += columns
                }
                row += 1
            }
        }
        nashiGaussianBlur(&samples, width: across.count, height: down.count, channels: 4,
                          sigmaX: across.sigma, sigmaY: down.sigma)

        // The part of the picture the blur reaches, in the source's columns and rows.
        let reach = (x: across.padding * across.size, y: down.padding * down.size)
        var from = (x: max(clip.x - area.x, left - reach.x), y: max(area.y + area.height - clip.y - clip.height, top - reach.y))
        var to = (x: min(clip.x - area.x + clip.width, right + reach.x), y: min(area.y + area.height - clip.y, bottom + reach.y))
        if opaque {
            // All of the extent, which an opaque color fills however faint the blur is there.
            from = (max(0, clip.x - area.x), max(0, area.y + area.height - clip.y - clip.height))
            to = (min(area.width, clip.x - area.x + clip.width), min(area.height, area.y + area.height - clip.y))
        }
        guard from.x < to.x, from.y < to.y else { return }
        let output = Pixels(x: area.x + from.x, y: area.y + area.height - to.y,
                            width: to.x - from.x, height: to.y - from.y)
        let cut = !opaque ? nil : OpaqueCut(
            inverse: flat.inverted(), extent: extent,
            opacity: nashiUnfaded ? 1 : min(1, max(0, self.opacity)))
        let result = bitmap(output)
        let target = result.data!.assumingMemoryBound(to: UInt8.self)
        interpolate(samples, across, down, columns: from.x..<to.x, rows: from.y..<to.y,
                    into: target, rowBytes: result.bytesPerRow) { pixel, column, row in
            cut?.apply(&pixel, at: CGPoint(x: CGFloat(area.x + column) + 0.5,
                                           y: CGFloat(area.y + area.height - row) - 0.5))
        }
        if ctx.nashiComposite(target, rowBytes: result.bytesPerRow, x: output.x, y: output.y,
                              width: output.width, height: output.height) { return }
        guard let image = result.makeImage() else { nashiUnimplemented("View.blur(radius:opaque:)") }
        ctx.saveGState()
        ctx.concatenate(transform.inverted())
        ctx.interpolationQuality = .none
        ctx.draw(image, in: output.rect)
        ctx.restoreGState()
    }

    /// Writes the pixels of these columns and rows of the source, interpolated between the cells.
    private func interpolate(_ samples: [Float], _ across: Cells, _ down: Cells, columns: Range<Int>,
                             rows: Range<Int>, into target: UnsafeMutablePointer<UInt8>, rowBytes: Int,
                             finish: (inout SIMD4<Float>, Int, Int) -> Void) {
        let places = columns.map { across.around($0) }
        var line = [Float](repeating: 0, count: across.count * 4)
        samples.withUnsafeBufferPointer { samples in
            line.withUnsafeMutableBufferPointer { line in
                places.withUnsafeBufferPointer { places in
                    let cells = samples.baseAddress!, between = line.baseAddress!
                    var row = rows.lowerBound
                    while row < rows.upperBound {
                        let (above, below, fraction) = down.around(row)
                        let upper = cells + above * across.count * 4, lower = cells + below * across.count * 4
                        var index = 0
                        while index < line.count {
                            between[index] = upper[index] + (lower[index] - upper[index]) * fraction
                            index += 1
                        }
                        var out = target + (row - rows.lowerBound) * rowBytes
                        var column = 0
                        while column < places.count {
                            let (near, far, part) = places[column]
                            let first = between + near * 4, second = between + far * 4
                            var pixel = SIMD4<Float>.zero
                            var channel = 0
                            while channel < 4 {
                                pixel[channel] = first[channel] + (second[channel] - first[channel]) * part
                                channel += 1
                            }
                            finish(&pixel, columns.lowerBound + column, row)
                            channel = 0
                            while channel < 4 {
                                let value = pixel[channel] + 0.5
                                out[channel] = value < 255 ? UInt8(value > 0 ? value : 0) : 255
                                channel += 1
                            }
                            out += 4
                            column += 1
                        }
                        row += 1
                    }
                }
            }
        }
    }

    private func pixels(_ rect: CGRect) -> Pixels {
        guard [rect.minX, rect.minY, rect.width, rect.height].allSatisfy({ abs($0) <= 16384 }) else {
            nashiUnimplemented("View.blur(radius:opaque:)")
        }
        return Pixels(x: Int(rect.minX), y: Int(rect.minY), width: Int(rect.width), height: Int(rect.height))
    }

    private func bitmap(_ area: Pixels) -> CGContext {
        guard area.width > 0, area.height > 0, area.width <= 32768, area.height <= 32768,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: area.width, height: area.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              context.data != nil else {
            nashiUnimplemented("View.blur(radius:opaque:)")
        }
        return context
    }
}
