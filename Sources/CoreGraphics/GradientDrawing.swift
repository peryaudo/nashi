// SPDX-License-Identifier: Apache-2.0

// Painting a gradient into a bitmap context, from docs/spec/CoreGraphics/Gradients.md.
internal import NashiRuntime
internal import FoundationEssentials
import Glibc

// U15: the ramp is sampled at the midpoints of a number of cells that grows
// with its device-space length.
struct RampCells {
    // The parameter keeps 24 fractional bits, and the cells cover it as if
    // there were 1/258 of a cell fewer (`quantization_boundary_*`).
    private static let parameterSteps = 16_777_216.0
    private static let shortfall = 1.0 / 258
    let count: Double

    init(length: Double) {
        count = 16 * (((length + 1) / 16).rounded(.down) + 1) - 2
    }

    // The cell, counted from 1, of a parameter within the ramp.
    func cell(_ t: Double) -> Double {
        let parameter = (t * Self.parameterSteps).rounded(.down) / Self.parameterSteps
        return max(1, (parameter * (count - Self.shortfall)).rounded(.down) + 1)
    }

    // Cell 0 and cell `count` + 1 lie just beyond the ramp's ends.
    func center(ofCell cell: Double) -> Double { (cell - 0.5) / count }

    func midpoint(_ t: Double) -> Double { center(ofCell: cell(t)) }
}

extension CGContext {
    public func drawLinearGradient(_ gradient: CGGradient, start: CGPoint, end: CGPoint,
                                   options: CGGradientDrawingOptions) {
        let extensions = GradientExtensions(rawValue: options.rawValue)
        paint(gradient, length: rampLength(from: start, to: end), extensions: extensions,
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
        let length = rampLength(from: startCenter, radius: startRadius, to: endCenter, radius: endRadius)
        paint(gradient, length: length, extensions: extensions,
              member: "CGContext.drawRadialGradient(_:startCenter:startRadius:endCenter:endRadius:options:)") { point in
            GradientGeometry.radial(at: (Double(point.x), Double(point.y)),
                                    start: (Double(startCenter.x), Double(startCenter.y)),
                                    startRadius: Double(startRadius),
                                    end: (Double(endCenter.x), Double(endCenter.y)),
                                    endRadius: Double(endRadius), extensionOptions: extensions)
        }
    }

    // The length in device space along which a linear ramp runs.
    func rampLength(from start: CGPoint, to end: CGPoint) -> Double {
        let from = start.applying(deviceTransform), to = end.applying(deviceTransform)
        return hypot(Double(to.x - from.x), Double(to.y - from.y))
    }

    // The same for a radial ramp.
    func rampLength(from startCenter: CGPoint, radius startRadius: CGFloat,
                    to endCenter: CGPoint, radius endRadius: CGFloat) -> Double {
        // The farthest a point of the circle travels in device space: the
        // transformed center distance and the radius change at the largest stretch.
        let from = startCenter.applying(deviceTransform), to = endCenter.applying(deviceTransform)
        let squares = Double(deviceTransform.a * deviceTransform.a + deviceTransform.b * deviceTransform.b + deviceTransform.c * deviceTransform.c + deviceTransform.d * deviceTransform.d)
        let determinant = Double(deviceTransform.a * deviceTransform.d - deviceTransform.b * deviceTransform.c)
        let stretch = ((squares + max(0, squares * squares - 4 * determinant * determinant).squareRoot()) / 2)
            .squareRoot()
        let length = hypot(Double(to.x - from.x), Double(to.y - from.y))
            + stretch * abs(abs(Double(endRadius)) - abs(Double(startRadius)))
        return length
    }

    // Calls `body` for each pixel the clip covers, with its center in user space.
    func forEachClippedPixel(_ body: (_ row: Int, _ x: Int, _ amount: UInt8, _ center: CGPoint) -> Void) {
        let inverse = deviceTransform.inverted()
        for row in 0..<pixelHeight {
            for x in 0..<pixelWidth {
                let amount = Self.coverageProduct(255, state.clip?[row * pixelWidth + x] ?? 255)
                guard amount != 0 else { continue }
                body(row, x, amount,
                     CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(pixelHeight - row) - 0.5).applying(inverse))
            }
        }
    }

    // Fills the clip with the color at each pixel center's ramp parameter.
    private func paint(_ gradient: CGGradient, length: Double, extensions: GradientExtensions,
                       member: String, parameter: (CGPoint) -> Double?) {
        // A singular transform paints nothing (U28).
        guard validTransform, length.isFinite else { return }
        // Floating-point bitmaps are not determined.
        guard drawingPixelBytes <= 4 else { nashiUnimplemented(member) }
        let mapping = HeadroomMapping(headroom: gradient.contentHeadroom, space: gradient.space,
                                      destination: storedColorSpace, member: member)
        let cells = RampCells(length: length)
        var colors: [Double: BlendPixel] = [:]
        paintSources { center in
            guard var t = parameter(center) else { return nil }
            if t > 0 && t <= 1 { t = cells.midpoint(t) }
            // Every parameter beyond an end has that end's color.
            t = min(2, max(-1, t))
            if let known = colors[t] { return known }
            guard let components = gradient.ramp.color(at: t, extensionOptions: extensions) else { return nil }
            var values = components.map { CGFloat($0) }
            if let mapping { values = mapping.map(values, member: member) }
            let source = pixel(values, in: gradient.space, member: member)
            colors[t] = source
            return source
        }
    }

    // Composites over the clip the premultiplied source that `source` gives for each pixel center.
    func paintSources(_ source: (CGPoint) -> BlendPixel?) {
        let skips = drawingSkipsAlpha
        guard let mode = skips ? blendOperation.onSkippedAlpha : blendOperation else { return }
        let channels = drawingChannels
        painted = true
        forEachClippedPixel { row, x, amount, center in
            guard let source = source(center) else { return }
            composite(at: row * drawingStride + x * drawingPixelBytes, channels: channels,
                      skippedByte: skips ? mode.compositesSkippedByte : nil) {
                if storedAlphaInfo == .alphaOnly {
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
                                              hasAlphaByte: storedBitsPerPixel == 16)
                }
                return mode.composite(source: source, destination: $0, coverage: Double(amount) / 255, levels: 255)
            }
        }
    }

    // A ramp color in the bitmap's space, with the context's alpha not yet applied.
    func rampColor(_ values: [CGFloat], in space: CGColorSpace,
                   member: String) -> (components: [CGFloat], alpha: CGFloat) {
        let color = values.withUnsafeBufferPointer {
            CGColor(colorSpace: space, components: $0.baseAddress!)!
        }
        guard let destination = storedColorSpace,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let result = converted.components else { nashiUnimplemented(member) }
        return (Array(result.dropLast()), converted.alpha)
    }

    // A ramp color as a premultiplied source of 8-bit levels in the bitmap's space.
    func pixel(_ values: [CGFloat], in space: CGColorSpace, member: String) -> BlendPixel {
        let (result, ownAlpha) = rampColor(values, in: space, member: member)
        // A deferred bitmap would have to widen for a color outside the unit range.
        if deferred && result.contains(where: { $0 < -1 / 1024 || $0 > 1 + 1 / 1024 }) {
            nashiUnimplemented(member)
        }
        let alpha = Self.clamp(ownAlpha) * state.alpha
        func level(_ value: CGFloat) -> Double { Double((Self.clamp(value) * alpha * 255).rounded()) / 255 }
        if storedColorSpace?.model == .monochrome {
            let gray = level(result[0])
            return BlendPixel(gray, gray, gray, level(1))
        }
        return BlendPixel(level(result[0]), level(result[1]), level(result[2]), level(1))
    }
}
