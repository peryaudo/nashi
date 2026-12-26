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
    internal override var accessibilityDefaults: AccessibilityDefaults { AccessibilityDefaults(traits: .image) }
    open var isHighlighted = false {
        didSet {
            if oldValue != isHighlighted {
                endAnimation()
                updateContents()
            }
        }
    }

    public convenience init(image: UIImage?) { self.init(image: image, highlightedImage: nil) }
    public convenience init(image: UIImage?, highlightedImage: UIImage?) {
        self.init(frame: CGRect(origin: .zero, size: (image ?? highlightedImage)?.size ?? .zero))
        self.image = image
        self.highlightedImage = highlightedImage
        // Initializer assignments do not run the image property observer.
        updateContents()
    }
    private func updateContents() {
        let shown = (isHighlighted ? highlightedImage ?? image : image)?
            .nashiPreferring(preferredSymbolConfiguration)
            .nashiVariant(dark: effectiveUserInterfaceStyle == .dark)
        layer.contents = shown?.cgImage
        updateTint(shown)
        layer.isOpaque = shown?.cgImage == nil
        if let shown, shown.cgImage != nil {
            // Q45, Q51: an animated image leaves the layer's scale as it was.
            if shown.images == nil { layer.contentsScale = shown.scale }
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

    // UIImageView Q24–Q28: a template takes the view's tint of the moment it is
    // drawn, even when the image carries its own; any other image keeps its own.
    private func updateTint(_ shown: UIImage?) {
        if shown?.nashiIsTemplate == true {
            layer.contentsTint = { [weak self] in
                nonisolated(unsafe) var color: CGColor?
                MainActor.assumeIsolated {
                    if let self { color = self.tintColor?.resolvedColor(with: self.styleTraits).cgColor }
                }
                guard let color else { nashiUnimplemented("UIImageView.tintColor") }
                return color
            }
        } else if let tint = shown?.nashiTint {
            layer.contentsTint = { [weak self] in
                nonisolated(unsafe) var color: CGColor?
                MainActor.assumeIsolated {
                    if let self { color = tint.resolvedColor(with: self.styleTraits).cgColor }
                }
                return color ?? tint.cgColor
            }
        } else {
            layer.contentsTint = nil
        }
    }

    internal override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        let shown = isHighlighted ? highlightedImage ?? image : image
        if shown?.hasVariants == true { updateContents() }
    }

    internal var sizingImage: UIImage? {
        (animationImages?.first ?? highlightedAnimationImages?.first ?? image ?? highlightedImage)?
            .nashiPreferring(preferredSymbolConfiguration)
            .nashiVariant(dark: effectiveUserInterfaceStyle == .dark)
    }

    // UIImageView Q32–Q36, Q43: a change of the timing, the highlight or the array
    // in use stops the animation; the layer keeps the still image throughout.
    open var animationImages: [UIImage]? { didSet { endAnimation() } }
    open var highlightedAnimationImages: [UIImage]? { didSet { if isHighlighted { endAnimation() } } }
    open var animationDuration: TimeInterval = 0 { didSet { endAnimation() } }
    open var animationRepeatCount: Int = 0 { didSet { endAnimation() } }
    open private(set) var isAnimating = false
    private var animationEnd: Timer?
    private var detachedEnd: Timer?
    private var isFinite = false

    // D4–D6: the array that the highlight state shows.
    private var selectedAnimationImages: [UIImage]? {
        guard isHighlighted else { return animationImages }
        return highlightedAnimationImages ?? (highlightedImage == nil ? animationImages : nil)
    }

    open func startAnimating() {
        guard let images = selectedAnimationImages else { return }
        endAnimation()
        isAnimating = true
        guard animationRepeatCount > 0, !images.isEmpty else { return }
        isFinite = true
        if window == nil { endAtNextTurnOutsideWindow() }
        let cycle = animationDuration > 0 ? animationDuration : TimeInterval(images.count) / 30
        let total = cycle * TimeInterval(animationRepeatCount)
        guard total.isFinite else { return }
        animationEnd = schedule(after: total) { $0.endAnimation() }
    }
    private func schedule(after interval: TimeInterval, _ action: @escaping @MainActor (UIImageView) -> Void) -> Timer {
        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { if let self { action(self) } }
        }
        RunLoop.main.add(timer, forMode: .common)
        return timer
    }
    // Q44, Q50: a finite animation is over at a run loop turn outside a window.
    private func endAtNextTurnOutsideWindow() {
        detachedEnd?.invalidate()
        detachedEnd = schedule(after: 0) { if $0.window == nil { $0.endAnimation() } }
    }
    internal func windowDidChange() {
        if isAnimating && isFinite && window == nil { endAtNextTurnOutsideWindow() }
    }
    open func stopAnimating() { endAnimation() }
    private func endAnimation() {
        animationEnd?.invalidate()
        animationEnd = nil
        detachedEnd?.invalidate()
        detachedEnd = nil
        isFinite = false
        isAnimating = false
    }
    /// Whether the screen would show frames that the layer does not hold.
    internal var showsAnimationFrames: Bool {
        if isAnimating { return selectedAnimationImages?.isEmpty == false }
        let shown = isHighlighted ? highlightedImage ?? image : image
        return shown?.images?.contains { $0.cgImage !== shown?.cgImage } == true
    }

    open var adjustsImageSizeForAccessibilityContentSizeCategory: Bool {
        get { nashiUnimplemented("UIImageView.adjustsImageSizeForAccessibilityContentSizeCategory") }
        set { nashiUnimplemented("UIImageView.adjustsImageSizeForAccessibilityContentSizeCategory") }
    }
    open var preferredSymbolConfiguration: UIImage.SymbolConfiguration? { didSet { updateContents() } }
    open var imageDynamicRange: UIImage.DynamicRange {
        nashiUnimplemented("UIImageView.imageDynamicRange")
    }
    open var preferredImageDynamicRange: UIImage.DynamicRange {
        get { nashiUnimplemented("UIImageView.preferredImageDynamicRange") }
        set { nashiUnimplemented("UIImageView.preferredImageDynamicRange") }
    }
}
