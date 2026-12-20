// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// UIImageView.md Q1–Q7, Q10–Q22, Q31, Q40.
@MainActor
@objc(UIImageView)
open class UIImageView: UIView {
    open var image: UIImage? { didSet { updateContents() } }
    open var highlightedImage: UIImage?
    open var isHighlighted = false { didSet { if oldValue != isHighlighted { updateContents() } } }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        layer.isOpaque = true
        layer.displaysAssignedContents = true
    }
    public convenience init(image: UIImage?) { self.init(image: image, highlightedImage: nil) }
    public convenience init(image: UIImage?, highlightedImage: UIImage?) {
        self.init(frame: CGRect(origin: .zero, size: (image ?? highlightedImage)?.size ?? .zero))
        self.image = image
        self.highlightedImage = highlightedImage
        // Initializer assignments do not run the image property observer.
        updateContents()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIImageView.init(coder:)") }

    private func updateContents() {
        let shown = isHighlighted ? highlightedImage ?? image : image
        layer.contents = shown?.cgImage
        layer.contentsUsesTemplate = shown?.renderingMode == .alwaysTemplate
        layer.isOpaque = shown?.cgImage == nil
        if let shown, shown.cgImage != nil {
            layer.contentsScale = shown.scale
            let orientation = shown.imageOrientation
            layer.contentsSwapsAxes = [.left, .right, .leftMirrored, .rightMirrored].contains(orientation)
            // Orientations act on the layer's upright, normalized contents.
            switch orientation {
            case .up: layer.contentsOrientation = .identity
            case .down: layer.contentsOrientation = CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: 1, ty: 1)
            case .left: layer.contentsOrientation = CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 1)
            case .right: layer.contentsOrientation = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 1, ty: 0)
            case .upMirrored: layer.contentsOrientation = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 1, ty: 0)
            case .downMirrored: layer.contentsOrientation = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 1)
            case .leftMirrored: layer.contentsOrientation = CGAffineTransform(a: 0, b: 1, c: 1, d: 0, tx: 0, ty: 0)
            case .rightMirrored: layer.contentsOrientation = CGAffineTransform(a: 0, b: -1, c: -1, d: 0, tx: 1, ty: 1)
            default: nashiUnimplemented("UIImageView.imageOrientation")
            }
            let caps = shown.capInsets
            layer.contentsCapInsets = CGRect(x: caps.left, y: caps.top, width: caps.right, height: caps.bottom)
            if caps == .zero {
                layer.contentsCenter = CGRect(x: 0, y: 0, width: 1, height: 1)
                layer.contentsCapCenter = nil
            } else {
                let adjustment: CGFloat = shown.resizingMode == .stretch ? 0.5 / shown.scale : 0
                let size = shown.size
                layer.contentsCenter = CGRect(x: (caps.left + adjustment) / size.width,
                    y: (caps.top + adjustment) / size.height,
                    width: (size.width - caps.left - caps.right - 2 * adjustment) / size.width,
                    height: (size.height - caps.top - caps.bottom - 2 * adjustment) / size.height)
                layer.contentsCapCenter = layer.contentsCenter
            }
        }
    }

    private var sizingImage: UIImage? { animationImages?.first ?? highlightedAnimationImages?.first ?? image ?? highlightedImage }
    open override var intrinsicContentSize: CGSize {
        guard let image = sizingImage, image.cgImage != nil else { return CGSize(width: -1, height: -1) }
        let insets = image.alignmentRectInsets
        return CGSize(width: image.size.width - insets.left - insets.right,
                      height: image.size.height - insets.top - insets.bottom)
    }
    open override func sizeThatFits(_ size: CGSize) -> CGSize { sizingImage?.size ?? .zero }
    open override func sizeToFit() { frame = CGRect(origin: frame.origin, size: sizeThatFits(bounds.size)) }
    open override var isOpaque: Bool {
        get { layer.isOpaque }
        set { layer.isOpaque = newValue }
    }
    open override var clearsContextBeforeDrawing: Bool {
        get { clearsContext }
        set { clearsContext = newValue }
    }
    private var clearsContext = true
    private var viewScale: CGFloat = 1
    open override var contentScaleFactor: CGFloat {
        get { viewScale }
        set { viewScale = newValue; layer.contentsScale = newValue }
    }
    private static let gravities: [CALayerContentsGravity] = [
        .resize, .resizeAspect, .resizeAspectFill, .resize, .center, .bottom, .top,
        .left, .right, .bottomLeft, .bottomRight, .topLeft, .topRight
    ]
    open override var contentMode: UIView.ContentMode {
        get {
            if layer.needsDisplayOnBoundsChange { return .redraw }
            return ContentMode(rawValue: Self.gravities.firstIndex(of: layer.contentsGravity) ?? 4)!
        }
        set {
            guard Self.gravities.indices.contains(newValue.rawValue) else { nashiUnimplemented("UIImageView.contentMode") }
            layer.needsDisplayOnBoundsChange = newValue == .redraw
            if newValue != .redraw { layer.contentsGravity = Self.gravities[newValue.rawValue] }
        }
    }
    open override func setNeedsDisplay() { layer.setNeedsDisplay() }
    open override func setNeedsDisplay(_ rect: CGRect) { layer.setNeedsDisplay(rect) }

    open var animationImages: [UIImage]?
    open var highlightedAnimationImages: [UIImage]?
    open var animationDuration: TimeInterval = 0
    open var animationRepeatCount: Int = 0
    open var isAnimating: Bool { false } // Q34: no animation is running before a successful start.
    open func startAnimating() {
        if animationImages != nil || (isHighlighted && highlightedAnimationImages != nil) {
            nashiUnimplemented("UIImageView.startAnimating()")
        }
    }
    open func stopAnimating() { /* Q34: stopping a nonrunning view leaves it stopped. */ }
    open var adjustsImageSizeForAccessibilityContentSizeCategory: Bool {
        get { nashiUnimplemented("UIImageView.adjustsImageSizeForAccessibilityContentSizeCategory") }
        set { nashiUnimplemented("UIImageView.adjustsImageSizeForAccessibilityContentSizeCategory") }
    }
    open var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
        get { nashiUnimplemented("UIImageView.preferredSymbolConfiguration") }
        set { nashiUnimplemented("UIImageView.preferredSymbolConfiguration") }
    }
    open var imageDynamicRange: UIImage.DynamicRange {
        nashiUnimplemented("UIImageView.imageDynamicRange")
    }
    open var preferredImageDynamicRange: UIImage.DynamicRange {
        get { nashiUnimplemented("UIImageView.preferredImageDynamicRange") }
        set { nashiUnimplemented("UIImageView.preferredImageDynamicRange") }
    }
}
