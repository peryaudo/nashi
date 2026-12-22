// SPDX-License-Identifier: Apache-2.0

// Drawing an image into the current context: docs/spec/UIKit/UIImage.md,
// D8–D9, D15–D24, U11–U40 and "Target implementation slice".
import Foundation
import CoreGraphics
internal import NashiRuntime

extension UIImage {
    // U25: tiles of the image's size anchored at the origin, under the context's alpha and mode.
    func nashiDrawPattern(in rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(), nashiDraws(rect), let cgImage else { return }
        guard images == nil else { nashiUnimplemented("UIImage.drawAsPattern(in:)") }
        // D24 has a pattern ignore the fill color, which leaves an untinted template open.
        guard renderingMode != .alwaysTemplate || nashiTint != nil else {
            nashiUnimplemented("UIImage.drawAsPattern(in:)")
        }
        let size = size
        guard nashiDraws(CGRect(origin: .zero, size: size)) else { return }
        context.saveGState()
        context.clip(to: rect)
        let stored = nashiOrient(context, into: size)
        context.draw(nashiTint.map { nashiTintedImage(cgImage, color: $0.cgColor) } ?? cgImage,
                     in: CGRect(origin: .zero, size: stored), byTiling: true)
        context.restoreGState()
    }

    // U22: an empty, negative, null or infinite rectangle draws nothing.
    private func nashiDraws(_ rect: CGRect) -> Bool {
        !rect.isNull && !rect.isInfinite && rect.origin.x.isFinite && rect.origin.y.isFinite &&
            rect.size.width.isFinite && rect.size.height.isFinite && rect.size.width > 0 && rect.size.height > 0
    }

    // U23: without a current context nothing happens. U16–U17, U21: the call's
    // mode and alpha replace the context's.
    func nashiDraw(in rect: CGRect, blendMode: CGBlendMode, alpha: CGFloat) {
        guard let context = UIGraphicsGetCurrentContext(), nashiDraws(rect), let cgImage else { return }
        guard images == nil else { nashiUnimplemented("UIImage.draw(in:)") }
        var image = cgImage
        if let tint = nashiTint {
            image = nashiTintedImage(image, color: tint.cgColor)
        } else if renderingMode == .alwaysTemplate {
            image = nashiTintedImage(image, color: context.nashiFillColor)
        }
        context.saveGState()
        context.setBlendMode(blendMode)
        context.setAlpha(alpha.isNaN ? 0 : min(max(alpha, 0), 1))
        context.translateBy(x: rect.origin.x, y: rect.origin.y)
        let stored = nashiOrient(context, into: rect.size)
        let target = CGRect(origin: .zero, size: stored)
        // U36: zero insets on a resizable image tile it whole, or stretch as a plain one.
        if nashiResizable && (capInsets != .zero || resizingMode == .tile) {
            nashiDrawParts(image, in: target, context: context)
        } else {
            context.draw(image, in: target)
        }
        context.restoreGState()
    }

    // The stored image drawn upright into a bitmap of `width` by `height` pixels.
    func nashiBitmap(of image: CGImage, width: Int, height: Int, opaque: Bool) -> CGImage? {
        let alpha: CGImageAlphaInfo = opaque ? .noneSkipFirst : .premultipliedFirst
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: alpha.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        else { return nil }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        let stored = nashiOrient(context, into: CGSize(width: width, height: height))
        context.draw(image, in: CGRect(origin: .zero, size: stored))
        return context.makeImage()
    }

    // The orientation's map from the stored axes to the displayed ones (D9).
    private var nashiOrientationAxes: (a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat) {
        switch imageOrientation {
        case .down: return (-1, 0, 0, -1)
        case .left: return (0, -1, 1, 0)
        case .right: return (0, 1, -1, 0)
        case .upMirrored: return (-1, 0, 0, 1)
        case .downMirrored: return (1, 0, 0, -1)
        case .leftMirrored: return (0, 1, 1, 0)
        case .rightMirrored: return (0, -1, -1, 0)
        default: return (1, 0, 0, 1)
        }
    }

    // Leaves the context in the stored image's own axes, y upward as Core
    // Graphics draws, and returns the size the stored image takes there.
    private func nashiOrient(_ context: CGContext, into size: CGSize) -> CGSize {
        let (a, b, c, d) = nashiOrientationAxes
        let stored = a == 0 ? CGSize(width: size.height, height: size.width) : size
        context.concatenate(CGAffineTransform(a: a, b: b, c: c, d: d,
                                              tx: a < 0 || c < 0 ? size.width : 0,
                                              ty: b < 0 || d < 0 ? size.height : 0))
        context.translateBy(x: 0, y: stored.height)
        context.scaleBy(x: 1, y: -1)
        return stored
    }

    // The nine parts (D17–D18), cut along the stored axes and turned with them.
    private func nashiDrawParts(_ image: CGImage, in target: CGRect, context: CGContext) {
        let caps = capInsets
        // U37, U39: with insets, the source is as wide and high as `size`, laid
        // on the stored axes from their origin, turned image or not.
        let region = caps == .zero ? nil : size
        let ctm = context.ctm
        func axis(pixels: Int, extent: CGFloat?, length: CGFloat, deviceScale: CGFloat,
                  insets: (lead: CGFloat, trail: CGFloat)) -> ((CGFloat) -> LayerImageAxisSample)? {
            // A context coarser than the image takes only that many source pixels per point.
            let perPoint = region == nil ? scale : min(scale, deviceScale)
            let extent = extent ?? CGFloat(pixels) / scale
            guard perPoint > 0, perPoint.isFinite, extent > 0, extent.isFinite else { return nil }
            let lead = insets.lead > 0 ? min(insets.lead, extent) : 0
            let trail = insets.trail > 0 ? min(insets.trail, extent - lead) : 0
            // U38: the leading cap keeps its size in a destination too small for both.
            let leading = min(lead, length), trailing = min(trail, length - leading)
            let tiles = resizingMode == .tile
            return { fraction in
                let position = fraction * length
                let low: CGFloat, high: CGFloat, source: CGFloat, ratio: CGFloat
                // A partly covered pixel at the far edge asks for position == length,
                // which belongs to the last part that has any room.
                if position < leading || leading >= length {
                    (low, high, source, ratio) = (0, lead, position, 1)
                } else if trailing > 0 && position >= length - trailing {
                    (low, high, ratio) = (extent - trail, extent, trailing / trail)
                    source = low + (position - (length - trailing)) / ratio
                } else {
                    (low, high) = (lead, extent - trail)
                    let center = high - low, room = length - leading - trailing, offset = position - leading
                    if center <= 0 {
                        (source, ratio) = (low, 1)
                    } else if tiles {
                        let within = offset.truncatingRemainder(dividingBy: center)
                        (source, ratio) = (low + (within == 0 && position >= length ? center : within), 1)
                    } else {
                        (source, ratio) = (low + offset * center / room, room / center)
                    }
                }
                // The region can end past the image, whose edge pixel then stands there.
                let first = max(0, min(pixels - 1, Int((low * perPoint + 1e-7).rounded(.down))))
                let last = max(first + 1, min(pixels, Int((high * perPoint - 1e-7).rounded(.up))))
                return LayerImageAxisSample(coordinate: source * perPoint - CGFloat(first), offset: first,
                                            count: last - first, deviceScale: ratio * deviceScale / perPoint)
            }
        }
        guard let x = axis(pixels: image.width, extent: region?.width, length: target.width,
                           deviceScale: (ctm.a * ctm.a + ctm.b * ctm.b).squareRoot(),
                           insets: (caps.left, caps.right)),
              let y = axis(pixels: image.height, extent: region?.height, length: target.height,
                           deviceScale: (ctm.c * ctm.c + ctm.d * ctm.d).squareRoot(),
                           insets: (caps.top, caps.bottom)) else { return }
        context.drawMappedImage(image, in: target) { u, v in (x(u), y(v), false) }
    }
}
