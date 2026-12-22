// SPDX-License-Identifier: Apache-2.0

// Painting a gradient into a bitmap context, from docs/spec/CoreGraphics/Gradients.md.
internal import NashiRuntime
internal import FoundationEssentials
import Glibc

// U15: the ramp is sampled at the midpoints of a number of cells that grows
// with its device-space length.
private struct GradientCells {
    // A sample this little above a cell boundary still takes the lower cell.
    private static let boundaryResolution = 512.0
    let count: Double

    init(length: Double) {
        count = 16 * (((length + 1) / 16).rounded(.down) + 1) - 2
    }

    func midpoint(_ t: Double) -> Double {
        let boundary = (t * count * Self.boundaryResolution).rounded(.down) / Self.boundaryResolution
        return (max(1, boundary.rounded(.up)) - 0.5) / count
    }
}

extension CGContext {
    public func drawLinearGradient(_ gradient: CGGradient, start: CGPoint, end: CGPoint,
                                   options: CGGradientDrawingOptions) {
        let extensions = GradientExtensions(rawValue: options.rawValue)
        let from = start.applying(ctm), to = end.applying(ctm)
        paint(gradient, length: hypot(Double(to.x - from.x), Double(to.y - from.y)), extensions: extensions,
              member: "CGContext.drawLinearGradient(_:start:end:options:)") { point in
            GradientGeometry.linear(at: (Double(point.x), Double(point.y)),
                                    start: (Double(start.x), Double(start.y)),
                                    end: (Double(end.x), Double(end.y)))
        }
    }

    public func drawRadialGradient(_ gradient: CGGradient, startCenter: CGPoint, startRadius: CGFloat,
                                   endCenter: CGPoint, endRadius: CGFloat,
                                   options: CGGradientDrawingOptions) {
        let extensions = GradientExtensions(rawValue: options.rawValue)
        // The farthest a point of the circle travels in device space: the
        // transformed center distance and the radius change at the largest stretch.
        let from = startCenter.applying(ctm), to = endCenter.applying(ctm)
        let squares = Double(ctm.a * ctm.a + ctm.b * ctm.b + ctm.c * ctm.c + ctm.d * ctm.d)
        let determinant = Double(ctm.a * ctm.d - ctm.b * ctm.c)
        let stretch = ((squares + max(0, squares * squares - 4 * determinant * determinant).squareRoot()) / 2)
            .squareRoot()
        let length = hypot(Double(to.x - from.x), Double(to.y - from.y))
            + stretch * abs(abs(Double(endRadius)) - abs(Double(startRadius)))
        paint(gradient, length: length, extensions: extensions,
              member: "CGContext.drawRadialGradient(_:startCenter:startRadius:endCenter:endRadius:options:)") { point in
            GradientGeometry.radial(at: (Double(point.x), Double(point.y)),
                                    start: (Double(startCenter.x), Double(startCenter.y)),
                                    startRadius: Double(startRadius),
                                    end: (Double(endCenter.x), Double(endCenter.y)),
                                    endRadius: Double(endRadius), extensionOptions: extensions)
        }
    }

    // Fills the clip with the color at each pixel center's ramp parameter.
    private func paint(_ gradient: CGGradient, length: Double, extensions: GradientExtensions,
                       member: String, parameter: (CGPoint) -> Double?) {
        // A singular transform paints nothing (U28).
        guard validTransform, length.isFinite else { return }
        // The tone mapping of a higher headroom, and half-float bitmaps, are not determined.
        guard gradient.contentHeadroom <= 1, drawingPixelBytes != 8 else { nashiUnimplemented(member) }
        let skips = drawingSkipsAlpha
        guard let mode = skips ? blendOperation.onSkippedAlpha : blendOperation else { return }
        let cells = GradientCells(length: length)
        let inverse = ctm.inverted()
        let channels = drawingChannels
        var colors: [Double: BlendPixel] = [:]
        painted = true
        for row in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let amount = Self.coverageProduct(255, state.clip?[row * pixelWidth + x] ?? 255)
                guard amount != 0 else { continue }
                let center = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(pixelHeight - row) - 0.5).applying(inverse)
                guard var t = parameter(center) else { continue }
                if t > 0 && t <= 1 { t = cells.midpoint(t) }
                // Every parameter beyond an end has that end's color.
                t = min(2, max(-1, t))
                let source: BlendPixel
                if let known = colors[t] {
                    source = known
                } else if let components = gradient.ramp.color(at: t, extensionOptions: extensions) {
                    source = pixel(components, in: gradient.space, member: member)
                    colors[t] = source
                } else {
                    continue
                }
                composite(at: row * drawingStride + x * drawingPixelBytes, channels: channels,
                          skippedByte: skips ? mode.compositesSkippedByte : nil) {
                    if alphaInfo == .alphaOnly {
                        var result = $0
                        result.w = mode.compositeAlphaOnly(source: source.w, destination: $0.w,
                                                           coverage: Double(amount) / 255)
                        return result
                    }
                    if composesGrayAlpha(mode) {
                        return BlendOperation.compositeNonseparableGrayAlpha(
                            source: source, destination: $0, coverage: Double(amount) / 255)
                    }
                    if drawsGray && !mode.isNonseparable {
                        return mode.compositeGray(source: source, destination: $0, coverage: amount,
                                                  hasAlphaByte: bitsPerPixel == 16)
                    }
                    return mode.composite(source: source, destination: $0, coverage: Double(amount) / 255, levels: 255)
                }
            }
        }
    }

    // A ramp color as a premultiplied source of 8-bit levels in the bitmap's space.
    private func pixel(_ components: [Double], in space: CGColorSpace, member: String) -> BlendPixel {
        let values = components.map { CGFloat($0) }
        let color = values.withUnsafeBufferPointer {
            CGColor(colorSpace: space, components: $0.baseAddress!)!
        }
        guard let destination = storedColorSpace,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let result = converted.components else { nashiUnimplemented(member) }
        // A deferred bitmap would have to widen for a color outside the unit range.
        if deferred && result.contains(where: { $0 < -1 / 1024 || $0 > 1 + 1 / 1024 }) {
            nashiUnimplemented(member)
        }
        let alpha = Self.clamp(converted.alpha) * state.alpha
        func level(_ value: CGFloat) -> Double { Double((Self.clamp(value) * alpha * 255).rounded()) / 255 }
        if destination.model == .monochrome {
            let gray = level(result[0])
            return BlendPixel(gray, gray, gray, level(1))
        }
        return BlendPixel(level(result[0]), level(result[1]), level(result[2]), level(1))
    }
}
