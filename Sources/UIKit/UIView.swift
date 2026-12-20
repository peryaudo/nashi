// SPDX-License-Identifier: Apache-2.0

// Model hierarchy and geometry from docs/spec/UIKit/UIView.md.
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

@MainActor
@objc(UIResponder)
open class UIResponder: NSObject {
    open var next: UIResponder? { /* TouchEvents D24: a plain responder has no next responder. */ nil }
    // Focus is held weakly by the window, independently of the touch responder chain.
    // A responder that refuses resignation can retain focus after its view is detached.
    private weak var firstResponderWindow: UIWindow?
    internal var focusWindow: UIWindow? {
        if let window = self as? UIWindow { return window }
        if let view = self as? UIView { return view.window }
        if let controller = self as? UIViewController { return controller.viewIfLoaded?.window }
        return nil
    }
    // docs/spec/UIKit/TouchEvents.md: focus_default_responder.
    open var canBecomeFirstResponder: Bool { false }
    // docs/spec/UIKit/TouchEvents.md: focus_default_responder.
    open var canResignFirstResponder: Bool { true }
    open var isFirstResponder: Bool { firstResponderWindow?.focusedResponder === self }
    @discardableResult
    open func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard let window = focusWindow else { return false }
        guard canBecomeFirstResponder, focusWindow === window else { return false }
        if let previous = window.focusedResponder, previous !== self {
            guard previous.resignFirstResponder(), focusWindow === window else { return false }
        }
        guard window.focusedResponder == nil || window.focusedResponder === self else { return false }
        window.focusedResponder = self
        firstResponderWindow = window
        return true
    }
    @discardableResult
    open func resignFirstResponder() -> Bool {
        guard let window = firstResponderWindow, window.focusedResponder === self, canResignFirstResponder,
              firstResponderWindow === window, window.focusedResponder === self else { return false }
        window.focusedResponder = nil
        firstResponderWindow = nil
        return true
    }
    open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesBegan(touches, with: event) } }
    open func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesMoved(touches, with: event) } }
    open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesEnded(touches, with: event) } }
    open func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesCancelled(touches, with: event) } }
}

@MainActor
@objc(UIView)
open class UIView: UIResponder, @preconcurrency NSCoding {
    internal weak var owningController: UIViewController?
    open override var next: UIResponder? {
        if let owningController { return owningController }
        return superview
    }
    private let backingLayer: CALayer
    private var ownTint: UIColor?
    private var layoutPending = true
    private var cachedSubviews: [UIView]?
    private weak var attachedWindow: UIWindow?
    private var hasAttachedWindow = false
    private static var animationsEnabled = true
    // The layer owner is weak and has cleared when the parent begins teardown.
    private var releasingSuperview: Unmanaged<UIView>?
    private static let defaultTint = UIColor(red: 0, green: 136.0 / 255, blue: 1, alpha: 1)

    public init(frame: CGRect) {
        backingLayer = (Self.layerClass as! NSObject.Type).init() as! CALayer
        super.init()
        backingLayer.backingView = self
        backingLayer.bounds = CGRect(origin: .zero, size: frame.size)
        precondition(frame.size.width.isFinite && frame.size.height.isFinite)
        backingLayer.frame = frame
        if self is UIWindow { backingLayer.isHidden = true }
    }
    public override convenience init() { self.init(frame: .zero) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIView.encode(with:)") }

    open class var layerClass: AnyClass { CALayer.self }
    open var layer: CALayer { backingLayer }
    private var layerSubviews: [UIView] { (layer.sublayers ?? []).compactMap { $0.backingView as? UIView } }
    open var subviews: [UIView] {
        if let cachedSubviews { return cachedSubviews }
        let children = layerSubviews
        cachedSubviews = children
        return children
    }
    open var superview: UIView? {
        releasingSuperview?.takeUnretainedValue() ?? layer.superlayer?.backingView as? UIView
    }
    isolated deinit {
        for child in layerSubviews {
            guard child.layer.superlayer === layer else { continue }
            child.releasingSuperview = Unmanaged.passUnretained(self)
            willRemoveSubview(child)
            child.willMove(toSuperview: nil)
            let hadWindow = child.hasAttachedWindow
            if hadWindow { child.willChangeWindow(nil) }
            child.layer.removeFromSuperlayer()
            cachedSubviews = nil
            child.updateWindow(nil)
            child.releasingSuperview = nil
            if hadWindow { child.didChangeWindow() }
            child.didMoveToSuperview()
        }
    }
    open var frame: CGRect {
        get { layer.frame }
        set {
            precondition(newValue.size.width.isFinite && newValue.size.height.isFinite)
            let previousSize = layer.bounds.size
            layer.frame = newValue
            if previousSize != layer.bounds.size { setNeedsLayout() }
        }
    }
    open var bounds: CGRect {
        get { layer.bounds }
        set {
            let previous = layer.bounds
            layer.bounds = newValue
            if previous != layer.bounds { setNeedsLayout() }
        }
    }
    open var center: CGPoint {
        get { layer.position }
        set { layer.position = newValue }
    }
    open var transform: CGAffineTransform {
        get { layer.affineTransform() }
        set { layer.setAffineTransform(newValue) }
    }
    open var transform3D: CATransform3D {
        get { layer.transform }
        set { layer.transform = newValue }
    }
    open var anchorPoint: CGPoint {
        get { layer.anchorPoint }
        set { layer.anchorPoint = newValue }
    }
    open var clipsToBounds: Bool {
        get { layer.masksToBounds }
        set { layer.masksToBounds = newValue }
    }
    open var isHidden: Bool {
        get { layer.isHidden }
        set { layer.isHidden = newValue }
    }
    open var alpha: CGFloat {
        get { CGFloat(layer.opacity) }
        set { layer.opacity = Float(newValue) }
    }
    open var backgroundColor: UIColor? {
        get { layer.backgroundColor.map(UIColor.init(cgColor:)) }
        set { layer.backgroundColor = newValue?.cgColor }
    }
    open var tintColor: UIColor! {
        get {
            if let ownTint { return ownTint }
            if let parent = superview { return parent.tintColor ?? Self.defaultTint }
            return self is UIWindow ? nil : Self.defaultTint
        }
        set {
            let previous = tintColor
            ownTint = newValue
            if previous != tintColor { notifyTintChange() }
        }
    }
    private func notifyTintChange() {
        tintColorDidChange()
        for child in subviews where child.ownTint == nil { child.notifyTintChange() }
    }
    // Default callback has no work (docs/spec/UIKit/UIView.md, Appearance).
    open func tintColorDidChange() {}
    open var window: UIWindow? { attachedWindow }
    // TouchEvents focus_remove_from_window and focus_remove_ancestor record an attempt
    // before removal, and a second attempt when the first refused.
    private func resignFocus(in previousWindow: UIWindow?, movingTo newWindow: UIWindow?) {
        guard let previousWindow, previousWindow !== newWindow,
              let responder = previousWindow.focusedResponder,
              responder === self || responder === owningController else { return }
        _ = responder.resignFirstResponder()
    }
    private func updateWindow(_ newWindow: UIWindow?) {
        let previousWindow = attachedWindow
        attachedWindow = newWindow
        hasAttachedWindow = newWindow != nil
        resignFocus(in: previousWindow, movingTo: newWindow)
        for child in layerSubviews { child.updateWindow(newWindow) }
    }
    open var tag: Int = 0
    open func viewWithTag(_ tag: Int) -> UIView? {
        if self.tag == tag { return self }
        for child in subviews {
            if let found = child.viewWithTag(tag) { return found }
        }
        return nil
    }
    open func isDescendant(of view: UIView) -> Bool {
        self === view || superview?.isDescendant(of: view) == true
    }
    open func didAddSubview(_ subview: UIView) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willRemoveSubview(_ subview: UIView) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willMove(toSuperview newSuperview: UIView?) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func didMoveToSuperview() { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willMove(toWindow newWindow: UIWindow?) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func didMoveToWindow() { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }

    private func willChangeWindow(_ newWindow: UIWindow?) {
        resignFocus(in: attachedWindow, movingTo: newWindow)
        willMove(toWindow: newWindow)
        for child in subviews { child.willChangeWindow(newWindow) }
    }
    private func didChangeWindow() {
        for child in subviews { child.didChangeWindow() }
        didMoveToWindow()
    }
    private func attach(_ view: UIView, position: ([CALayer]) -> Int) {
        precondition(!isDescendant(of: view), "View hierarchy must be acyclic")
        let oldParent = view.superview
        let moved = oldParent !== self
        let newWindow = self as? UIWindow ?? window
        let windowChanged = view.window !== newWindow
        let previousTint = view.tintColor
        if moved {
            if windowChanged { view.willChangeWindow(newWindow) }
            oldParent?.willRemoveSubview(view)
            view.willMove(toSuperview: self)
        }
        var layers = layer.sublayers ?? []
        layers.removeAll { $0 === view.layer }
        let index = position(layers)
        layers.insert(view.layer, at: index)
        layer.sublayers = layers
        oldParent?.cachedSubviews = nil
        cachedSubviews = nil
        if moved {
            view.updateWindow(newWindow)
            if windowChanged { view.didChangeWindow() }
            view.didMoveToSuperview()
        }
        setNeedsLayout()
        didAddSubview(view)
        if moved {
            if previousTint != view.tintColor { view.notifyTintChange() }
            else if view.ownTint != nil {
                for child in view.subviews where child.ownTint == nil { child.notifyTintChange() }
            }
        }
    }
    open func addSubview(_ view: UIView) { attach(view) { $0.count } }
    open func insertSubview(_ view: UIView, at index: Int) {
        guard index >= 0 else { return }
        attach(view) { min(index, $0.count) }
    }
    private func insert(_ view: UIView, relativeTo sibling: UIView, above: Bool) {
        guard view !== sibling else { return }
        attach(view) { layers in
            layers.firstIndex { $0 === sibling.layer }.map { $0 + (above ? 1 : 0) } ?? layers.count
        }
    }
    open func insertSubview(_ view: UIView, aboveSubview siblingSubview: UIView) {
        insert(view, relativeTo: siblingSubview, above: true)
    }
    open func insertSubview(_ view: UIView, belowSubview siblingSubview: UIView) {
        insert(view, relativeTo: siblingSubview, above: false)
    }
    open func bringSubviewToFront(_ view: UIView) {
        guard view.superview === self else { return }
        layer.addSublayer(view.layer)
        cachedSubviews = nil
        setNeedsLayout()
    }
    open func sendSubviewToBack(_ view: UIView) {
        guard view.superview === self else { return }
        layer.insertSublayer(view.layer, at: 0)
        cachedSubviews = nil
        setNeedsLayout()
    }
    open func exchangeSubview(at index1: Int, withSubviewAt index2: Int) {
        var layers = layer.sublayers ?? []
        guard layers.indices.contains(index1), layers.indices.contains(index2) else { return }
        layers.swapAt(index1, index2)
        layer.sublayers = layers
        cachedSubviews = nil
        setNeedsLayout()
    }
    open func removeFromSuperview() {
        guard let parent = superview else { return }
        let hadWindow = window != nil
        parent.willRemoveSubview(self)
        willMove(toSuperview: nil)
        if hadWindow { willChangeWindow(nil) }
        layer.removeFromSuperlayer()
        updateWindow(nil)
        parent.cachedSubviews = nil
        parent.setNeedsLayout()
        if hadWindow { didChangeWindow() }
        didMoveToSuperview()
    }
    open func convert(_ point: CGPoint, to view: UIView?) -> CGPoint {
        guard let target = view ?? window else { return point }
        return layer.convert(point, to: target.layer)
    }
    open func convert(_ point: CGPoint, from view: UIView?) -> CGPoint {
        guard let source = view ?? window else { return point }
        return layer.convert(point, from: source.layer)
    }
    open func convert(_ rect: CGRect, to view: UIView?) -> CGRect {
        guard let target = view ?? window else { return rect }
        return layer.convert(rect, to: target.layer)
    }
    open func convert(_ rect: CGRect, from view: UIView?) -> CGRect {
        guard let source = view ?? window else { return rect }
        return layer.convert(rect, from: source.layer)
    }
    open func setNeedsLayout() { layoutPending = true }
    open func layoutIfNeeded() {
        if layoutPending {
            layoutPending = false
            layoutSubviews()
        }
        for child in subviews { child.layoutIfNeeded() }
    }

    // Compile-only API declarations; behavior awaits the corresponding areas.
    open var isOpaque: Bool {
        get { nashiUnimplemented("UIView.isOpaque") }
        set { nashiUnimplemented("UIView.isOpaque") }
    }
    open var tintAdjustmentMode: UIView.TintAdjustmentMode {
        get { nashiUnimplemented("UIView.tintAdjustmentMode") }
        set { nashiUnimplemented("UIView.tintAdjustmentMode") }
    }
    open var clearsContextBeforeDrawing: Bool {
        get { nashiUnimplemented("UIView.clearsContextBeforeDrawing") }
        set { nashiUnimplemented("UIView.clearsContextBeforeDrawing") }
    }
    open var mask: UIView? {
        get { nashiUnimplemented("UIView.mask") }
        set { nashiUnimplemented("UIView.mask") }
    }
    open var isUserInteractionEnabled = true
    open var isMultipleTouchEnabled: Bool {
        get { nashiUnimplemented("UIView.isMultipleTouchEnabled") }
        set { nashiUnimplemented("UIView.isMultipleTouchEnabled") }
    }
    open var isExclusiveTouch: Bool {
        get { nashiUnimplemented("UIView.isExclusiveTouch") }
        set { nashiUnimplemented("UIView.isExclusiveTouch") }
    }
    open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !isHidden, isUserInteractionEnabled, alpha > CGFloat(Float(0.01)), self.point(inside: point, with: event) else { return nil }
        for child in subviews.reversed() {
            if let hit = child.hitTest(child.convert(point, from: self), with: event) { return hit }
        }
        return self
    }
    open func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        point.x >= bounds.minX && point.x < bounds.maxX && point.y >= bounds.minY && point.y < bounds.maxY
    }
    private var recognizers: [UIGestureRecognizer]?
    open var gestureRecognizers: [UIGestureRecognizer]? {
        get { recognizers }
        set {
            for recognizer in recognizers ?? [] { removeGestureRecognizer(recognizer) }
            for recognizer in newValue ?? [] where recognizer.view == nil || recognizer.view === self {
                addGestureRecognizer(recognizer)
            }
        }
    }
    open func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        guard gestureRecognizer.owner !== self else { return }
        gestureRecognizer.owner?.removeGestureRecognizer(gestureRecognizer)
        gestureRecognizer.owner = self
        if recognizers == nil { recognizers = [] }
        recognizers?.append(gestureRecognizer)
    }
    open func removeGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        guard gestureRecognizer.owner === self else { return }
        recognizers?.removeAll { $0 === gestureRecognizer }
        gestureRecognizer.owner = nil
    }
    open func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { /* TouchEvents D41: true by default. */ true }
    open func updateTraitsIfNeeded() { nashiUnimplemented("UIView.updateTraitsIfNeeded()") }
    open var preservesSuperviewLayoutMargins: Bool {
        get { nashiUnimplemented("UIView.preservesSuperviewLayoutMargins") }
        set { nashiUnimplemented("UIView.preservesSuperviewLayoutMargins") }
    }
    open func layoutMarginsDidChange() { nashiUnimplemented("UIView.layoutMarginsDidChange()") }
    open func safeAreaInsetsDidChange() { nashiUnimplemented("UIView.safeAreaInsetsDidChange()") }
    open var insetsLayoutMarginsFromSafeArea: Bool {
        get { nashiUnimplemented("UIView.insetsLayoutMarginsFromSafeArea") }
        set { nashiUnimplemented("UIView.insetsLayoutMarginsFromSafeArea") }
    }
    open func systemLayoutSizeFitting(_ targetSize: CGSize) -> CGSize { nashiUnimplemented("UIView.systemLayoutSizeFitting(_:)") }
    open var intrinsicContentSize: CGSize { nashiUnimplemented("UIView.intrinsicContentSize") }
    open func invalidateIntrinsicContentSize() { nashiUnimplemented("UIView.invalidateIntrinsicContentSize()") }
    open func alignmentRect(forFrame frame: CGRect) -> CGRect { nashiUnimplemented("UIView.alignmentRect(forFrame:)") }
    open func frame(forAlignmentRect alignmentRect: CGRect) -> CGRect { nashiUnimplemented("UIView.frame(forAlignmentRect:)") }
    open var forFirstBaselineLayout: UIView { nashiUnimplemented("UIView.forFirstBaselineLayout") }
    open var forLastBaselineLayout: UIView { nashiUnimplemented("UIView.forLastBaselineLayout") }
    open func needsUpdateConstraints() -> Bool { nashiUnimplemented("UIView.needsUpdateConstraints()") }
    open func setNeedsUpdateConstraints() { nashiUnimplemented("UIView.setNeedsUpdateConstraints()") }
    open func updateConstraints() { nashiUnimplemented("UIView.updateConstraints()") }
    open func updateConstraintsIfNeeded() { nashiUnimplemented("UIView.updateConstraintsIfNeeded()") }
    open var hasAmbiguousLayout: Bool { nashiUnimplemented("UIView.hasAmbiguousLayout") }
    open func exerciseAmbiguityInLayout() { nashiUnimplemented("UIView.exerciseAmbiguityInLayout()") }
    open var contentMode: UIView.ContentMode {
        get { nashiUnimplemented("UIView.contentMode") }
        set { nashiUnimplemented("UIView.contentMode") }
    }
    open func sizeThatFits(_ size: CGSize) -> CGSize { nashiUnimplemented("UIView.sizeThatFits(_:)") }
    open func sizeToFit() { nashiUnimplemented("UIView.sizeToFit()") }
    open var autoresizesSubviews: Bool {
        get { nashiUnimplemented("UIView.autoresizesSubviews") }
        set { nashiUnimplemented("UIView.autoresizesSubviews") }
    }
    // The default controller view has a recorded initial mask (AppLaunch Q14).
    // General autoresizing awaits its own implementation.
    internal var initialAutoresizingMask: UIView.AutoresizingMask?
    open var autoresizingMask: UIView.AutoresizingMask {
        get {
            guard let initialAutoresizingMask else { nashiUnimplemented("UIView.autoresizingMask") }
            return initialAutoresizingMask
        }
        set { nashiUnimplemented("UIView.autoresizingMask") }
    }
    // Default without constraints: https://developer.apple.com/documentation/uikit/uiview/layoutsubviews()
    open func layoutSubviews() {}
    // docs/spec/UIKit/UIView.md, default_layout_constants.
    open class var requiresConstraintBasedLayout: Bool { false }
    open var translatesAutoresizingMaskIntoConstraints: Bool {
        get { nashiUnimplemented("UIView.translatesAutoresizingMaskIntoConstraints") }
        set { nashiUnimplemented("UIView.translatesAutoresizingMaskIntoConstraints") }
    }
    open func draw(_ rect: CGRect) { nashiUnimplemented("UIView.draw(_:)") }
    open func setNeedsDisplay() { nashiUnimplemented("UIView.setNeedsDisplay()") }
    open func setNeedsDisplay(_ rect: CGRect) { nashiUnimplemented("UIView.setNeedsDisplay(_:)") }
    open var contentScaleFactor: CGFloat {
        get { nashiUnimplemented("UIView.contentScaleFactor") }
        set { nashiUnimplemented("UIView.contentScaleFactor") }
    }
    open var canBecomeFocused: Bool { nashiUnimplemented("UIView.canBecomeFocused") }
    // docs/spec/UIKit/UIView.md, animation_enabled_state (outside animation blocks).
    open class var inheritedAnimationDuration: TimeInterval { 0 }
    open var isFocused: Bool { nashiUnimplemented("UIView.isFocused") }
    open var focusGroupIdentifier: String? {
        get { nashiUnimplemented("UIView.focusGroupIdentifier") }
        set { nashiUnimplemented("UIView.focusGroupIdentifier") }
    }
    open var appliedContentSizeCategoryLimitsDescription: String { nashiUnimplemented("UIView.appliedContentSizeCategoryLimitsDescription") }
    open var restorationIdentifier: String? {
        get { nashiUnimplemented("UIView.restorationIdentifier") }
        set { nashiUnimplemented("UIView.restorationIdentifier") }
    }
    open func encodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIView.encodeRestorableState(with:)") }
    open func decodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIView.decodeRestorableState(with:)") }
    open func snapshotView(afterScreenUpdates afterUpdates: Bool) -> UIView? { nashiUnimplemented("UIView.snapshotView(afterScreenUpdates:)") }
    open func drawHierarchy(in rect: CGRect, afterScreenUpdates afterUpdates: Bool) -> Bool { nashiUnimplemented("UIView.drawHierarchy(in:afterScreenUpdates:)") }
    open func endEditing(_ force: Bool) -> Bool { nashiUnimplemented("UIView.endEditing(_:)") }
    open var accessibilityIgnoresInvertColors: Bool {
        get { nashiUnimplemented("UIView.accessibilityIgnoresInvertColors") }
        set { nashiUnimplemented("UIView.accessibilityIgnoresInvertColors") }
    }
    open var largeContentTitle: String? {
        get { nashiUnimplemented("UIView.largeContentTitle") }
        set { nashiUnimplemented("UIView.largeContentTitle") }
    }
    open var scalesLargeContentImage: Bool {
        get { nashiUnimplemented("UIView.scalesLargeContentImage") }
        set { nashiUnimplemented("UIView.scalesLargeContentImage") }
    }
    open var showsLargeContentViewer: Bool {
        get { nashiUnimplemented("UIView.showsLargeContentViewer") }
        set { nashiUnimplemented("UIView.showsLargeContentViewer") }
    }
    open class func animate(springDuration duration: TimeInterval = 0.5, bounce: CGFloat = 0.0, initialSpringVelocity: CGFloat = 0.0, delay: TimeInterval = 0.0, options: UIView.AnimationOptions = [], animations: () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(springDuration:bounce:initialSpringVelocity:delay:options:animations:completion:)") }
    open class func transition(with view: UIView, duration: TimeInterval, options: UIView.AnimationOptions = [], animations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.transition(with:duration:options:animations:completion:)") }
    open class func transition(from fromView: UIView, to toView: UIView, duration: TimeInterval, options: UIView.AnimationOptions = [], completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.transition(from:to:duration:options:completion:)") }
    open class func perform(_ animation: UIView.SystemAnimation, on views: [UIView], options: UIView.AnimationOptions = [], animations parallelAnimations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.perform(_:on:options:animations:completion:)") }
    open class func performWithoutAnimation(_ actionsWithoutAnimation: () -> Void) { nashiUnimplemented("UIView.performWithoutAnimation(_:)") }
    open class func modifyAnimations(withRepeatCount count: CGFloat, autoreverses: Bool, animations: () -> Void) { nashiUnimplemented("UIView.modifyAnimations(withRepeatCount:autoreverses:animations:)") }
    open class var layoutFittingCompressedSize: CGSize { .zero }
    open class var layoutFittingExpandedSize: CGSize { CGSize(width: 10000, height: 10000) }
    // docs/spec/UIKit/UIView.md, default_layout_constants.
    open class var noIntrinsicMetric: CGFloat { -1 }
    open class func setAnimationsEnabled(_ enabled: Bool) { UIView.animationsEnabled = enabled }
    open class var areAnimationsEnabled: Bool { UIView.animationsEnabled }
    open func setNeedsUpdateProperties() { nashiUnimplemented("UIView.setNeedsUpdateProperties()") }
    open func updateProperties() { nashiUnimplemented("UIView.updateProperties()") }
    open func updatePropertiesIfNeeded() { nashiUnimplemented("UIView.updatePropertiesIfNeeded()") }
    open class func animate(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.AnimationOptions = [], animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:delay:options:animations:completion:)") }
    open class func animate(withDuration duration: TimeInterval, animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:animations:completion:)") }
    open class func animate(withDuration duration: TimeInterval, animations: @escaping () -> Void) { nashiUnimplemented("UIView.animate(withDuration:animations:)") }
    open class func animateKeyframes(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.KeyframeAnimationOptions = [], animations: @escaping () -> Void, completion: (@Sendable (Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animateKeyframes(withDuration:delay:options:animations:completion:)") }
    open class func animateKeyframes(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.KeyframeAnimationOptions = [], animations: @escaping () -> Void) async -> Bool { nashiUnimplemented("UIView.animateKeyframes(withDuration:delay:options:animations:)") }
    open class func addKeyframe(withRelativeStartTime frameStartTime: Double, relativeDuration frameDuration: Double, animations: @escaping () -> Void) { nashiUnimplemented("UIView.addKeyframe(withRelativeStartTime:relativeDuration:animations:)") }
    open class func animate(withDuration duration: TimeInterval, delay: TimeInterval, usingSpringWithDamping dampingRatio: CGFloat, initialSpringVelocity velocity: CGFloat, options: UIView.AnimationOptions = [], animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:delay:usingSpringWithDamping:initialSpringVelocity:options:animations:completion:)") }
    @frozen public struct ContentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let scaleToFill = Self(rawValue: 0)!
        public static let scaleAspectFit = Self(rawValue: 1)!
        public static let scaleAspectFill = Self(rawValue: 2)!
        public static let redraw = Self(rawValue: 3)!
        public static let center = Self(rawValue: 4)!
        public static let top = Self(rawValue: 5)!
        public static let bottom = Self(rawValue: 6)!
        public static let left = Self(rawValue: 7)!
        public static let right = Self(rawValue: 8)!
        public static let topLeft = Self(rawValue: 9)!
        public static let topRight = Self(rawValue: 10)!
        public static let bottomLeft = Self(rawValue: 11)!
        public static let bottomRight = Self(rawValue: 12)!
    }
    @frozen public struct AnimationCurve: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let easeInOut = Self(rawValue: 0)!
        public static let easeIn = Self(rawValue: 1)!
        public static let easeOut = Self(rawValue: 2)!
        public static let linear = Self(rawValue: 3)!
    }
    @frozen public struct AnimationTransition: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let none = Self(rawValue: 0)!
        public static let flipFromLeft = Self(rawValue: 1)!
        public static let flipFromRight = Self(rawValue: 2)!
        public static let curlUp = Self(rawValue: 3)!
        public static let curlDown = Self(rawValue: 4)!
    }
    @frozen public struct SystemAnimation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }

        public static let delete = Self(rawValue: 0)!
    }
    @frozen public struct TintAdjustmentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let automatic = Self(rawValue: 0)!
        public static let normal = Self(rawValue: 1)!
        public static let dimmed = Self(rawValue: 2)!
    }
    @frozen public struct AnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.AnimationOptions { Self(rawValue: 1) }
        public static var allowUserInteraction: UIView.AnimationOptions { Self(rawValue: 2) }
        public static var beginFromCurrentState: UIView.AnimationOptions { Self(rawValue: 4) }
        public static var `repeat`: UIView.AnimationOptions { Self(rawValue: 8) }
        public static var autoreverse: UIView.AnimationOptions { Self(rawValue: 16) }
        public static var overrideInheritedDuration: UIView.AnimationOptions { Self(rawValue: 32) }
        public static var overrideInheritedCurve: UIView.AnimationOptions { Self(rawValue: 64) }
        public static var allowAnimatedContent: UIView.AnimationOptions { Self(rawValue: 128) }
        public static var showHideTransitionViews: UIView.AnimationOptions { Self(rawValue: 256) }
        public static var overrideInheritedOptions: UIView.AnimationOptions { Self(rawValue: 512) }
        public static var curveEaseInOut: UIView.AnimationOptions { Self(rawValue: 0) }
        public static var curveEaseIn: UIView.AnimationOptions { Self(rawValue: 65536) }
        public static var curveEaseOut: UIView.AnimationOptions { Self(rawValue: 131072) }
        public static var curveLinear: UIView.AnimationOptions { Self(rawValue: 196608) }
        public static var transitionFlipFromLeft: UIView.AnimationOptions { Self(rawValue: 1048576) }
        public static var transitionFlipFromRight: UIView.AnimationOptions { Self(rawValue: 2097152) }
        public static var transitionCurlUp: UIView.AnimationOptions { Self(rawValue: 3145728) }
        public static var transitionCurlDown: UIView.AnimationOptions { Self(rawValue: 4194304) }
        public static var transitionCrossDissolve: UIView.AnimationOptions { Self(rawValue: 5242880) }
        public static var transitionFlipFromTop: UIView.AnimationOptions { Self(rawValue: 6291456) }
        public static var transitionFlipFromBottom: UIView.AnimationOptions { Self(rawValue: 7340032) }
        public static var preferredFramesPerSecond30: UIView.AnimationOptions { Self(rawValue: 117440512) }
        public static var preferredFramesPerSecond60: UIView.AnimationOptions { Self(rawValue: 50331648) }
        public static var flushUpdates: UIView.AnimationOptions { Self(rawValue: 268435456) }
    }
    @frozen public struct KeyframeAnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.KeyframeAnimationOptions { Self(rawValue: 1) }
        public static var allowUserInteraction: UIView.KeyframeAnimationOptions { Self(rawValue: 2) }
        public static var beginFromCurrentState: UIView.KeyframeAnimationOptions { Self(rawValue: 4) }
        public static var `repeat`: UIView.KeyframeAnimationOptions { Self(rawValue: 8) }
        public static var autoreverse: UIView.KeyframeAnimationOptions { Self(rawValue: 16) }
        public static var overrideInheritedDuration: UIView.KeyframeAnimationOptions { Self(rawValue: 32) }
        public static var overrideInheritedOptions: UIView.KeyframeAnimationOptions { Self(rawValue: 512) }
        public static var calculationModeLinear: UIView.KeyframeAnimationOptions { Self(rawValue: 0) }
        public static var calculationModeDiscrete: UIView.KeyframeAnimationOptions { Self(rawValue: 1024) }
        public static var calculationModePaced: UIView.KeyframeAnimationOptions { Self(rawValue: 2048) }
        public static var calculationModeCubic: UIView.KeyframeAnimationOptions { Self(rawValue: 3072) }
        public static var calculationModeCubicPaced: UIView.KeyframeAnimationOptions { Self(rawValue: 4096) }
    }
    @frozen public struct AutoresizingMask: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var flexibleLeftMargin: UIView.AutoresizingMask { Self(rawValue: 1) }
        public static var flexibleWidth: UIView.AutoresizingMask { Self(rawValue: 2) }
        public static var flexibleRightMargin: UIView.AutoresizingMask { Self(rawValue: 4) }
        public static var flexibleTopMargin: UIView.AutoresizingMask { Self(rawValue: 8) }
        public static var flexibleHeight: UIView.AutoresizingMask { Self(rawValue: 16) }
        public static var flexibleBottomMargin: UIView.AutoresizingMask { Self(rawValue: 32) }
    }
    public enum Invalidations {
        public struct Configuration {
            public init() { nashiUnimplemented("UIView.Invalidations.Configuration.init()") }
        }
        public struct Constraints {
            public init() { nashiUnimplemented("UIView.Invalidations.Constraints.init()") }
        }
        public struct Display {
            public init() { nashiUnimplemented("UIView.Invalidations.Display.init()") }
        }
        public struct IntrinsicContentSize {
            public init() { nashiUnimplemented("UIView.Invalidations.IntrinsicContentSize.init()") }
        }
        public struct Layout {
            public init() { nashiUnimplemented("UIView.Invalidations.Layout.init()") }
        }
        public struct Properties {
            public init() { nashiUnimplemented("UIView.Invalidations.Properties.init()") }
        }
    }
    public struct LayoutRegion: Hashable {
        public enum AdaptivityAxis: Hashable { case horizontal, vertical }
        public static func margins(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.margins(cornerAdaptation:)") }
        public static func readableContent(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.readableContent(cornerAdaptation:)") }
        public static func safeArea(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.safeArea(cornerAdaptation:)") }
    }
}

@MainActor
@objc(UIWindow)
open class UIWindow: UIView {
    internal private(set) static weak var keyWindow: UIWindow?
    internal weak var focusedResponder: UIResponder?
    private var controller: UIViewController?
    private var presentedController: UIViewController?
    private var presentationContainer: UIView?
    private var contentContainer: UIView?
    private var appearancePending = false
    private var presentationGeneration = 0

    public convenience init() { self.init(frame: UIScreen.main.bounds) }

    open var rootViewController: UIViewController? {
        get { controller }
        set {
            guard controller !== newValue else { return }
            let previous = presentedController
            presentedController = nil
            appearancePending = false
            controller = newValue
            previous?.viewIfLoaded?.removeFromSuperview()
            if !isHidden { presentRoot() }
        }
    }
    open var screen: UIScreen = .main
    open var isKeyWindow: Bool { Self.keyWindow === self }
    open var canBecomeKey: Bool { /* D20: eligible unless overridden. */ true }
    open override var isHidden: Bool {
        get { super.isHidden }
        set {
            let changed = super.isHidden != newValue
            super.isHidden = newValue
            guard changed else { return }
            if newValue {
                if isKeyWindow {
                    Self.keyWindow = nil
                    resignKey()
                }
            } else {
                presentRoot()
            }
        }
    }
    private let windowResponder = WindowResponder()
    open override var next: UIResponder? { windowResponder }
    open func sendEvent(_ event: UIEvent) {
        guard let touch = event.touch else { return }
        switch touch.phase {
        case .began:
            guard let hit = hitTest(touch.position, with: event) else { return }
            touch.hitView = hit
            var candidates: [UIGestureRecognizer] = []
            var cursor: UIView? = hit
            while let view = cursor {
                candidates.append(contentsOf: view.gestureRecognizers ?? [])
                cursor = view.superview
            }
            touch.recognizers = candidates.filter { rec in
                rec.isEnabled && (rec.delegate?.gestureRecognizer?(rec, shouldReceive: event) ?? true)
                    && (rec.delegate?.gestureRecognizer?(rec, shouldReceive: touch) ?? true)
            }
            for rec in touch.recognizers ?? [] { rec.activeTouch = touch }
            if !(touch.recognizers ?? []).contains(where: { $0.delaysTouchesBegan }) {
                event.beganDelivered = true
                hit.touchesBegan([touch], with: event)
            }
        case .ended:
            let hit = touch.view
            var eligible: [UIGestureRecognizer] = []
            for rec in touch.recognizers ?? [] {
                guard rec.isEnabled, let tap = rec as? UITapGestureRecognizer else { rec.activeTouch = nil; continue }
                guard rec.delegate?.gestureRecognizerShouldBegin?(rec) ?? true,
                      rec.view?.gestureRecognizerShouldBegin(rec) ?? true else { rec.activeTouch = nil; continue }
                if tap.numberOfTapsRequired > 1 { nashiUnimplemented("UITapGestureRecognizer.numberOfTapsRequired") }
                if tap.numberOfTouchesRequired > 1 { nashiUnimplemented("UITapGestureRecognizer.numberOfTouchesRequired") }
                if tap.numberOfTapsRequired == 1 && tap.numberOfTouchesRequired == 1 {
                    eligible.append(rec)
                } else { rec.activeTouch = nil }
            }
            // D39: failure dependencies are determined anew for each attempt.
            var dependencies: [ObjectIdentifier: [UIGestureRecognizer]] = [:]
            for rec in eligible {
                dependencies[ObjectIdentifier(rec)] = eligible.filter { other in
                    guard other !== rec else { return false }
                    let requires = rec.delegate?.gestureRecognizer?(rec, shouldRequireFailureOf: other) ?? false
                    let requiredBy = other.delegate?.gestureRecognizer?(other, shouldBeRequiredToFailBy: rec) ?? false
                    return requires || requiredBy || rec.requiredRecognizers.contains { $0 === other }
                }
            }
            var winners: [UIGestureRecognizer] = []
            var pending = eligible
            while let index = pending.firstIndex(where: { rec in
                let required = dependencies[ObjectIdentifier(rec)] ?? []
                return !required.contains { other in pending.contains { $0 === other } }
            }) {
                let rec = pending.remove(at: index)
                let required = dependencies[ObjectIdentifier(rec)] ?? []
                let blocked = required.contains { other in winners.contains { $0 === other } }
                let simultaneous = winners.allSatisfy { other in
                    (rec.delegate?.gestureRecognizer?(rec, shouldRecognizeSimultaneouslyWith: other) ?? false)
                    || (other.delegate?.gestureRecognizer?(other, shouldRecognizeSimultaneouslyWith: rec) ?? false)
                }
                if !blocked && simultaneous && rec.isEnabled && rec.activeTouch === touch {
                    winners.append(rec)
                    rec.recognize()
                } else { rec.activeTouch = nil }
            }
            // A cycle cannot resolve by recognition of any of its members.
            for rec in pending { rec.activeTouch = nil }
            let suppressDelayedTouches = !event.beganDelivered && winners.contains { $0.delaysTouchesBegan }
            if suppressDelayedTouches || winners.contains(where: { $0.cancelsTouchesInView }) {
                if event.beganDelivered {
                    touch.currentPhase = .cancelled
                    hit?.touchesCancelled([touch], with: event)
                }
                touch.hitView = nil
            } else {
                if !event.beganDelivered {
                    touch.currentPhase = .began
                    hit?.touchesBegan([touch], with: event)
                    touch.currentPhase = .ended
                }
                hit?.touchesEnded([touch], with: event)
            }
        default: nashiUnimplemented("UIWindow.sendEvent(_:)")
        }
    }
    open func makeKeyAndVisible() {
        makeKey()
        isHidden = false
    }
    open func makeKey() {
        guard canBecomeKey, !isKeyWindow else { return }
        let previous = Self.keyWindow
        Self.keyWindow = self
        previous?.resignKey()
        guard isKeyWindow else { return }
        becomeKey()
    }
    open func becomeKey() { /* D21: default callback does nothing. */ }
    open func resignKey() { /* D21: default callback does nothing. */ }

    // Q12: the hierarchy contains two intermediate containers.
    private func presentRoot() {
        guard let controller, presentedController !== controller else { return }
        presentedController = controller
        appearancePending = true
        presentationGeneration += 1
        let generation = presentationGeneration
        guard let view = controller.view, isPresenting(controller, generation) else { return }
        let outer = presentationContainer ?? WindowPresentationView(frame: bounds)
        let inner = contentContainer ?? WindowPresentationView(frame: outer.bounds)
        presentationContainer = outer
        contentContainer = inner
        outer.removeFromSuperview()
        guard isPresenting(controller, generation) else { return }
        if inner.superview == nil { outer.addSubview(inner) }
        inner.addSubview(view)
        guard isPresenting(controller, generation) else {
            if self.controller?.viewIfLoaded !== view, view.superview === inner {
                view.removeFromSuperview()
            }
            return
        }
        resizeRoot()
        guard isPresenting(controller, generation) else { return }
        controller.viewWillAppear(false)
        guard isPresenting(controller, generation) else { return }
        addSubview(outer)
        RunLoop.main.perform { [weak self, weak controller] in
            MainActor.assumeIsolated {
                guard let self, let controller else { return }
                self.finishAppearance(controller, generation)
            }
        }
    }
    private func resizeRoot() {
        presentationContainer?.frame = bounds
        contentContainer?.frame = presentationContainer?.bounds ?? bounds
        presentedController?.viewIfLoaded?.frame = contentContainer?.bounds ?? bounds
    }
    private func isPresenting(_ controller: UIViewController, _ generation: Int) -> Bool {
        // Q16: hiding the window does not interrupt its first appearance.
        presentedController === controller && presentationGeneration == generation
    }

    private func finishAppearance(_ controller: UIViewController, _ generation: Int) {
        guard appearancePending, isPresenting(controller, generation) else { return }
        controller.viewIsAppearing(false)
        guard isPresenting(controller, generation) else { return }
        controller.viewWillLayoutSubviews()
        guard isPresenting(controller, generation) else { return }
        super.layoutIfNeeded()
        guard isPresenting(controller, generation) else { return }
        controller.viewDidLayoutSubviews()
        guard isPresenting(controller, generation) else { return }
        appearancePending = false
        controller.viewDidAppear(false)
    }
    open override func layoutSubviews() {
        super.layoutSubviews()
        resizeRoot()
    }
}

@MainActor
private final class WindowPresentationView: UIView {}

@MainActor
private final class WindowResponder: UIResponder {
    override var next: UIResponder? { UIApplication.shared }
}
