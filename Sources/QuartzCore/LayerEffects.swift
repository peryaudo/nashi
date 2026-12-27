// SPDX-License-Identifier: Apache-2.0

// Shadows, color matrices and blurs on a composed layer, for SwiftUI's effects
// (docs/spec/SwiftUI/ViewEffects.md, "Drawing").
import Foundation
import CoreGraphics
internal import NashiRuntime

internal enum NashiLayerEffect {
    /// Three rows of red, green, blue and a constant, on encoded unpremultiplied components.
    case colorMatrix([CGFloat])
    case shadow(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, radius: CGFloat, offset: CGSize)
    /// An opaque blur is cut at `extent`, or at the layer's bounds without one.
    case blur(radius: CGFloat, opaque: Bool, extent: CGRect?)
}

@_silgen_name("_NashiSetLayerClip")
@usableFromInline
internal func nashiSetLayerClip(_ layer: CALayer, _ path: CGPath, _ evenOdd: Bool, _ antialiased: Bool) {
    layer.nashiClipPath = path
    layer.nashiClipEvenOdd = evenOdd
    layer.nashiClipAntialiased = antialiased
}

@_silgen_name("_NashiLayerClipBounds")
@usableFromInline
internal func nashiLayerClipBounds(_ layer: CALayer) -> CGRect? {
    layer.nashiClipPath?.boundingBoxOfPath
}

@_silgen_name("_NashiAddLayerShadow")
@usableFromInline
internal func nashiAddLayerShadow(_ layer: CALayer, _ color: CGColor, _ radius: CGFloat, _ offset: CGSize) {
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let converted = color.converted(to: space, intent: .defaultIntent, options: nil),
          let c = converted.components, c.count == 4 else { nashiUnimplemented("View.shadow(color:radius:x:y:)") }
    layer.nashiEffects.append(.shadow(red: c[0], green: c[1], blue: c[2], alpha: c[3], radius: radius, offset: offset))
}

/// Adjacent matrices are one matrix: nothing is clamped between them.
@_silgen_name("_NashiAddLayerColorMatrix")
@usableFromInline
internal func nashiAddLayerColorMatrix(_ layer: CALayer, _ outer: [CGFloat]) {
    guard case .colorMatrix(let inner)? = layer.nashiEffects.last else {
        layer.nashiEffects.append(.colorMatrix(outer))
        return
    }
    var product = [CGFloat](repeating: 0, count: 12)
    for row in 0..<3 {
        for column in 0..<4 {
            var sum: CGFloat = column == 3 ? outer[row * 4 + 3] : 0
            for k in 0..<3 { sum += outer[row * 4 + k] * inner[k * 4 + column] }
            product[row * 4 + column] = sum
        }
    }
    layer.nashiEffects[layer.nashiEffects.count - 1] = .colorMatrix(product)
}

extension CALayer {
    /// Composes the layer in a transparency layer, without its last effect, and applies that effect.
    func renderEffects(in ctx: CGContext, _ render: (CGContext) -> Void) {
        let effect = nashiEffects.removeLast()
        defer { nashiEffects.append(effect) }
        if case let .blur(radius, opaque, extent) = effect {
            return renderBlurred(radius: radius, opaque: opaque, extent: extent ?? bounds, in: ctx, render)
        }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        // The layer's own opacity fades it and its shadow together.
        let fadesAfter: Bool
        if case .shadow = effect { fadesAfter = opacity < 1 && !nashiUnfaded } else { fadesAfter = false }
        if fadesAfter {
            ctx.setAlpha(CGFloat(opacity))
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
            nashiUnfaded = true
        }
        defer {
            if fadesAfter {
                ctx.endTransparencyLayer()
                nashiUnfaded = false
            }
        }
        let transform = ctx.nashiDeviceTransform
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        render(ctx)
        ctx.nashiFilterTransparencyLayer { pixels, width, height in
            switch effect {
            case .colorMatrix(let matrix):
                nashiApply(matrix, to: pixels, count: width * height)
            case let .shadow(red, green, blue, alpha, radius, offset):
                let scale = (transform.a * transform.a + transform.b * transform.b).squareRoot()
                nashiCastShadow(in: pixels, width: width, height: height, color: [red, green, blue], alpha: alpha,
                                sigma: radius * scale,
                                dx: Int((offset.width * transform.a + offset.height * transform.c).rounded()),
                                // The buffer's rows run against the device's y.
                                dy: -Int((offset.width * transform.b + offset.height * transform.d).rounded()))
            case .blur:
                break
            }
        }
        ctx.endTransparencyLayer()
    }
}

private func nashiApply(_ matrix: [CGFloat], to pixels: UnsafeMutablePointer<UInt8>, count: Int) {
    let m = matrix.map { Float($0) }
    for index in 0..<count {
        let pixel = pixels + index * 4
        let alpha = Float(pixel[3])
        guard alpha > 0 else { continue }
        let r = Float(pixel[0]) / alpha, g = Float(pixel[1]) / alpha, b = Float(pixel[2]) / alpha
        for row in 0..<3 {
            let value = m[row * 4] * r + m[row * 4 + 1] * g + m[row * 4 + 2] * b + m[row * 4 + 3]
            // A color may pass 1, and so its alpha here: compositing clamps what results.
            pixel[row] = UInt8(min(255, max(0, value) * alpha + 0.5))
        }
    }
}

/// Puts under the premultiplied pixels their alpha in the shadow's color, moved and blurred by a
/// Gaussian whose standard deviation is the radius.
private func nashiCastShadow(in pixels: UnsafeMutablePointer<UInt8>, width: Int, height: Int,
                             color: [CGFloat], alpha: CGFloat, sigma: CGFloat, dx: Int, dy: Int) {
    let cost = NashiCostParts.begin(.paintShadows)
    defer { NashiCostParts.end(cost) }
    guard sigma <= 512, abs(dx) <= 1 << 20, abs(dy) <= 1 << 20 else {
        nashiUnimplemented("View.shadow(color:radius:x:y:)")
    }
    var minX = width, minY = height, maxX = -1, maxY = -1
    // Most rows of the layer are clear: each is told from one comparison.
    let clear = [UInt8](repeating: 0, count: width * 4)
    for y in 0..<height {
        if memcmp(pixels + y * width * 4, clear, width * 4) == 0 { continue }
        let row = UnsafeRawPointer(pixels + y * width * 4)
        var x = 0
        while x < width {
            // Two clear pixels at once: most of the layer is.
            if x + 2 <= width && row.loadUnaligned(fromByteOffset: x * 4, as: UInt64.self) & 0xFF00_0000_FF00_0000 == 0 {
                x += 2
                continue
            }
            if pixels[(y * width + x) * 4 + 3] != 0 {
                (minX, maxX) = (min(minX, x), max(maxX, x))
                (minY, maxY) = (min(minY, y), max(maxY, y))
            }
            x += 1
        }
    }
    guard maxX >= 0 else { return }
    let reach = nashiGaussianReach(sigma: Double(sigma))
    let left = max(0, minX + dx - reach), right = min(width - 1, maxX + dx + reach)
    let top = max(0, minY + dy - reach), bottom = min(height - 1, maxY + dy + reach)
    guard left <= right, top <= bottom else { return }
    var alphas = [UInt8]()
    alphas.reserveCapacity((maxX - minX + 1) * (maxY - minY + 1))
    for y in minY...maxY {
        for x in minX...maxX { alphas.append(pixels[(y * width + x) * 4 + 3]) }
    }
    let key = NashiShadowKey(width: maxX - minX + 1, sigma: sigma, dx: dx, dy: dy, left: left - minX,
                             right: right - minX, top: top - minY, bottom: bottom - minY, alphas: alphas)
    let columns = right - left + 1
    let shadow = NashiShadowKey.kept(key) {
        nashiShadowPlane(key)
    }
    let premultiplied = color.map { Float($0 * alpha) } + [Float(alpha)]
    for y in top...bottom {
        for x in left...right {
            let pixel = pixels + (y * width + x) * 4
            let under = shadow[(y - top) * columns + x - left] * (1 - Float(pixel[3]) / 255)
            if under <= 0 { continue }
            for channel in 0..<4 {
                pixel[channel] = UInt8(min(255, Float(pixel[channel]) + under * premultiplied[channel] + 0.5))
            }
        }
    }
}

/// All that the blurred alpha of a shadow follows from: the alpha that casts it, the blur, the
/// offset, and where the shadow's rectangle lies from the box of that alpha.
private struct NashiShadowKey: Equatable {
    var width: Int
    var sigma: CGFloat
    var dx, dy, left, right, top, bottom: Int
    // Last, so that keys that differ elsewhere are told apart without comparing it.
    var alphas: [UInt8]

    /// The planes of the shadows last drawn, so that those of a screen that is pictured again are
    /// blurred once (docs/spec/SwiftUI/PictureCost.md, "What is kept").
    nonisolated(unsafe) private static var planes: [(key: NashiShadowKey, plane: [Float])] = []
    nonisolated(unsafe) private static var held = 0
    private static let lock = NSLock()
    // Bounds on the memory kept, not observed limits.
    private static let capacity = 1 << 26
    private static let entries = 256

    private var cost: Int {
        alphas.count + (right - left + 1) * (bottom - top + 1) * MemoryLayout<Float>.stride
    }

    static func kept(_ key: NashiShadowKey, _ make: () -> [Float]) -> [Float] {
        lock.lock()
        defer { lock.unlock() }
        if let index = planes.lastIndex(where: { $0.key == key }) {
            let found = planes.remove(at: index)
            planes.append(found)
            return found.plane
        }
        nashiPaintCounts.add(.shadows)
        let plane = make()
        if key.cost <= capacity {
            planes.append((key, plane))
            held += key.cost
            while held > capacity || planes.count > entries { held -= planes.removeFirst().key.cost }
        }
        return plane
    }
}

/// The alpha of `key` moved and blurred, over the shadow's rectangle.
private func nashiShadowPlane(_ key: NashiShadowKey) -> [Float] {
    let sigma = Double(key.sigma), reach = nashiGaussianReach(sigma: sigma)
    // The box of the casting alpha and the reach around it, which holds all the blur carries.
    let columns = key.width + 2 * reach, rows = key.alphas.count / key.width + 2 * reach
    var around = [Float](repeating: 0, count: columns * rows)
    for (index, value) in key.alphas.enumerated() {
        around[(index / key.width + reach) * columns + index % key.width + reach] = Float(value)
    }
    nashiGaussianBlur(&around, width: columns, height: rows, channels: 1, sigmaX: sigma, sigmaY: sigma)
    let width = key.right - key.left + 1
    var shadow = [Float](repeating: 0, count: width * (key.bottom - key.top + 1))
    for y in key.top...key.bottom {
        let row = y - key.dy + reach
        guard row >= 0, row < rows else { continue }
        for x in key.left...key.right {
            let column = x - key.dx + reach
            guard column >= 0, column < columns else { continue }
            shadow[(y - key.top) * width + x - key.left] = around[row * columns + column]
        }
    }
    return shadow
}
