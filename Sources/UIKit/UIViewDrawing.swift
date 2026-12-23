// SPDX-License-Identifier: Apache-2.0

// The backing store of a view that overrides draw(_:), from docs/spec/UIKit/DrawRect.md.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import ObjectiveC

// Internal Swift ABI entry points defined in CoreGraphics/BitmapContext.swift.
@_silgen_name("_NashiBeginViewDrawing")
private func nashiBeginViewDrawing(_ context: CGContext)
@_silgen_name("_NashiViewDrew")
private func nashiViewDrew(_ context: CGContext) -> Bool

extension UIView: @preconcurrency NashiLayerViewDrawing {
    internal var nashiOverridesDraw: Bool {
        let selector = sel_registerName("drawRect:")
        guard let own = class_getInstanceMethod(type(of: self), selector),
              let base = class_getInstanceMethod(UIView.self, selector) else {
            nashiUnimplemented("UIView.draw(_:) without a runtime method")
        }
        return unsafeBitCast(method_getImplementation(own), to: UInt.self)
            != unsafeBitCast(method_getImplementation(base), to: UInt.self)
    }

    package func nashiLayerNeedsDisplay() {
        if nashiDrawsContent { UIView.scheduleDrawing() }
    }

    package func nashiLayerNeedsLayout() { setNeedsLayout() }

    package func nashiDisplay(_ layer: CALayer) -> Bool {
        // A label draws its text itself; how a subclass's drawing joins it is not observed.
        if self is UILabel { nashiUnimplemented("UILabel.draw(_:)") }
        let scale = layer.contentsScale, bounds = layer.bounds
        // DrawRect Q6 and Q13: nothing is drawn, and the mark goes.
        guard scale > 0, scale.isFinite, bounds.width > 0, bounds.height > 0 else { return false }
        let width = (bounds.width * scale).rounded(.up), height = (bounds.height * scale).rounded(.up)
        guard width <= 16_384, height <= 16_384, bounds.minX.isFinite, bounds.minY.isFinite else {
            nashiUnimplemented("UIView.draw(_:) backing store of this size")
        }
        let background = layer.backgroundColor
        // DrawRect Q34 and Q35: the background color, if any, decides the format.
        let opaque = background.map { $0.alpha >= 1 } ?? layer.isOpaque
        guard let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipLast : .premultipliedLast).rawValue)
        else { nashiUnimplemented("UIView.draw(_:) backing store") }
        let pixels = CGRect(x: 0, y: 0, width: width, height: height)
        var previous: CGImage?
        if let backing = nashiBacking, (layer.contents as? CGImage) === backing.image,
           backing.opaque == opaque, backing.background == background,
           backing.image.width == context.width, backing.image.height == context.height {
            previous = backing.image
        }
        context.saveGState()
        context.setBlendMode(.copy)
        if let background {
            context.setFillColor(background)
            context.fill(pixels)
        } else if opaque, let previous, !layer.nashiContentsShown {
            // DrawRect Q37: an opaque store not yet rendered is drawn over.
            context.draw(previous, in: pixels)
        }
        context.restoreGState()
        context.translateBy(x: 0, y: height)
        context.scaleBy(x: scale, y: -scale)
        context.translateBy(x: -bounds.minX, y: -bounds.minY)
        nashiBeginViewDrawing(context)
        UIGraphicsPushContext(context)
        draw(bounds)
        UIGraphicsPopContext()
        // DrawRect Q38: a redraw that draws nothing keeps the last image, except
        // that a clearing, nonopaque view loses it and stays marked.
        if !nashiViewDrew(context), background == nil, previous != nil {
            guard clearsContext && !opaque else { return false }
            nashiBacking = nil
            layer.contents = nil
            return true
        }
        guard let image = context.makeImage() else { nashiUnimplemented("UIView.draw(_:) image") }
        nashiBacking = (image, opaque, background)
        layer.contents = image
        layer.nashiContentsIncludeBackground = background != nil
        layer.nashiContentsShown = false
        return false
    }
}
