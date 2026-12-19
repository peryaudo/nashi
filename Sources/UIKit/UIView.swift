// SPDX-License-Identifier: Apache-2.0

// Model hierarchy and geometry from docs/spec/UIKit/UIView.md.
import Foundation
import CoreGraphics
@_spi(NashiUIKit) import QuartzCore
internal import NashiRuntime

@MainActor
@objc(UIResponder)
open class UIResponder: NSObject {}

@MainActor
@objc(UIView)
open class UIView: UIResponder, @preconcurrency NSCoding {
    private let backingLayer: CALayer
    private var ownTint: UIColor?
    private var layoutPending = true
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
    open var subviews: [UIView] { (layer.sublayers ?? []).compactMap { $0.backingView as? UIView } }
    open var superview: UIView? {
        releasingSuperview?.takeUnretainedValue() ?? layer.superlayer?.backingView as? UIView
    }
    isolated deinit {
        for child in subviews {
            child.releasingSuperview = Unmanaged.passUnretained(self)
            willRemoveSubview(child)
            child.willMove(toSuperview: nil)
            let hadWindow = child.window != nil
            if hadWindow { child.willChangeWindow(nil) }
            child.layer.removeFromSuperlayer()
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
            layer.bounds = newValue
            setNeedsLayout()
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
        get { ownTint ?? superview?.tintColor ?? Self.defaultTint }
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
    open func tintColorDidChange() {}
    open var window: UIWindow? {
        guard let parent = superview else { return nil }
        return parent as? UIWindow ?? parent.window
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
    open func didAddSubview(_ subview: UIView) {}
    open func willRemoveSubview(_ subview: UIView) {}
    open func willMove(toSuperview newSuperview: UIView?) {}
    open func didMoveToSuperview() {}
    open func willMove(toWindow newWindow: UIWindow?) {}
    open func didMoveToWindow() {}

    private func willChangeWindow(_ newWindow: UIWindow?) {
        willMove(toWindow: newWindow)
        for child in subviews { child.willChangeWindow(newWindow) }
    }
    private func didChangeWindow() {
        for child in subviews { child.didChangeWindow() }
        didMoveToWindow()
    }
    private func attach(_ view: UIView, at index: Int) {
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
        layers.insert(view.layer, at: min(index, layers.count))
        layer.sublayers = layers
        if moved {
            if windowChanged { view.didChangeWindow() }
            view.didMoveToSuperview()
        }
        setNeedsLayout()
        didAddSubview(view)
        if moved {
            if previousTint != view.tintColor { view.notifyTintChange() }
            else if windowChanged {
                for child in view.subviews where child.ownTint == nil { child.notifyTintChange() }
            }
        }
    }
    open func addSubview(_ view: UIView) { attach(view, at: layer.sublayers?.count ?? 0) }
    open func insertSubview(_ view: UIView, at index: Int) {
        guard index >= 0 else { return }
        attach(view, at: index)
    }
    private func insert(_ view: UIView, relativeTo sibling: UIView, above: Bool) {
        guard view !== sibling else { return }
        let layers = (layer.sublayers ?? []).filter { $0 !== view.layer }
        let index = layers.firstIndex { $0 === sibling.layer }.map { $0 + (above ? 1 : 0) } ?? layers.count
        attach(view, at: index)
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
    }
    open func sendSubviewToBack(_ view: UIView) {
        guard view.superview === self else { return }
        layer.insertSublayer(view.layer, at: 0)
    }
    open func exchangeSubview(at index1: Int, withSubviewAt index2: Int) {
        var layers = layer.sublayers ?? []
        guard layers.indices.contains(index1), layers.indices.contains(index2) else { return }
        layers.swapAt(index1, index2)
        layer.sublayers = layers
    }
    open func removeFromSuperview() {
        guard let parent = superview else { return }
        let hadWindow = window != nil
        parent.willRemoveSubview(self)
        willMove(toSuperview: nil)
        if hadWindow { willChangeWindow(nil) }
        layer.removeFromSuperlayer()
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
    open var isUserInteractionEnabled: Bool {
        get { nashiUnimplemented("UIView.isUserInteractionEnabled") }
        set { nashiUnimplemented("UIView.isUserInteractionEnabled") }
    }
    open var isMultipleTouchEnabled: Bool {
        get { nashiUnimplemented("UIView.isMultipleTouchEnabled") }
        set { nashiUnimplemented("UIView.isMultipleTouchEnabled") }
    }
    open var isExclusiveTouch: Bool {
        get { nashiUnimplemented("UIView.isExclusiveTouch") }
        set { nashiUnimplemented("UIView.isExclusiveTouch") }
    }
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
    open var autoresizingMask: UIView.AutoresizingMask {
        get { nashiUnimplemented("UIView.autoresizingMask") }
        set { nashiUnimplemented("UIView.autoresizingMask") }
    }
    open func layoutSubviews() {}
    open class var requiresConstraintBasedLayout: Bool { nashiUnimplemented("UIView.requiresConstraintBasedLayout") }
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
    open class var inheritedAnimationDuration: TimeInterval { nashiUnimplemented("UIView.inheritedAnimationDuration") }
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
    open class var layoutFittingCompressedSize: CGSize { nashiUnimplemented("UIView.layoutFittingCompressedSize") }
    open class var layoutFittingExpandedSize: CGSize { nashiUnimplemented("UIView.layoutFittingExpandedSize") }
    open class var noIntrinsicMetric: CGFloat { nashiUnimplemented("UIView.noIntrinsicMetric") }
    open class func setAnimationsEnabled(_ enabled: Bool) { nashiUnimplemented("UIView.setAnimationsEnabled(_:)") }
    open class var areAnimationsEnabled: Bool { nashiUnimplemented("UIView.areAnimationsEnabled") }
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
    @frozen public enum ContentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case scaleToFill
        case scaleAspectFit
        case scaleAspectFill
        case redraw
        case center
        case top
        case bottom
        case left
        case right
        case topLeft
        case topRight
        case bottomLeft
        case bottomRight
        public init?(rawValue: Int) { nashiUnimplemented("UIView.ContentMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIView.ContentMode.rawValue") }
    }
    @frozen public enum AnimationCurve: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case easeInOut
        case easeIn
        case easeOut
        case linear
        public init?(rawValue: Int) { nashiUnimplemented("UIView.AnimationCurve.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIView.AnimationCurve.rawValue") }
    }
    @frozen public enum AnimationTransition: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case none
        case flipFromLeft
        case flipFromRight
        case curlUp
        case curlDown
        public init?(rawValue: Int) { nashiUnimplemented("UIView.AnimationTransition.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIView.AnimationTransition.rawValue") }
    }
    @frozen public enum SystemAnimation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case delete
        public init?(rawValue: UInt) { nashiUnimplemented("UIView.SystemAnimation.init(rawValue:)") }
        public var rawValue: UInt { nashiUnimplemented("UIView.SystemAnimation.rawValue") }
    }
    @frozen public enum TintAdjustmentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case automatic
        case normal
        case dimmed
        public init?(rawValue: Int) { nashiUnimplemented("UIView.TintAdjustmentMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIView.TintAdjustmentMode.rawValue") }
    }
    @frozen public struct AnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.layoutSubviews") }
        public static var allowUserInteraction: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.allowUserInteraction") }
        public static var beginFromCurrentState: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.beginFromCurrentState") }
        public static var `repeat`: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.repeat") }
        public static var autoreverse: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.autoreverse") }
        public static var overrideInheritedDuration: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.overrideInheritedDuration") }
        public static var overrideInheritedCurve: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.overrideInheritedCurve") }
        public static var allowAnimatedContent: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.allowAnimatedContent") }
        public static var showHideTransitionViews: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.showHideTransitionViews") }
        public static var overrideInheritedOptions: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.overrideInheritedOptions") }
        public static var curveEaseInOut: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.curveEaseInOut") }
        public static var curveEaseIn: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.curveEaseIn") }
        public static var curveEaseOut: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.curveEaseOut") }
        public static var curveLinear: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.curveLinear") }
        public static var transitionFlipFromLeft: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionFlipFromLeft") }
        public static var transitionFlipFromRight: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionFlipFromRight") }
        public static var transitionCurlUp: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionCurlUp") }
        public static var transitionCurlDown: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionCurlDown") }
        public static var transitionCrossDissolve: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionCrossDissolve") }
        public static var transitionFlipFromTop: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionFlipFromTop") }
        public static var transitionFlipFromBottom: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.transitionFlipFromBottom") }
        public static var preferredFramesPerSecond30: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.preferredFramesPerSecond30") }
        public static var preferredFramesPerSecond60: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.preferredFramesPerSecond60") }
        public static var flushUpdates: UIView.AnimationOptions { nashiUnimplemented("UIView.AnimationOptions.flushUpdates") }
    }
    @frozen public struct KeyframeAnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.layoutSubviews") }
        public static var allowUserInteraction: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.allowUserInteraction") }
        public static var beginFromCurrentState: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.beginFromCurrentState") }
        public static var `repeat`: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.repeat") }
        public static var autoreverse: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.autoreverse") }
        public static var overrideInheritedDuration: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.overrideInheritedDuration") }
        public static var overrideInheritedOptions: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.overrideInheritedOptions") }
        public static var calculationModeLinear: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.calculationModeLinear") }
        public static var calculationModeDiscrete: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.calculationModeDiscrete") }
        public static var calculationModePaced: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.calculationModePaced") }
        public static var calculationModeCubic: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.calculationModeCubic") }
        public static var calculationModeCubicPaced: UIView.KeyframeAnimationOptions { nashiUnimplemented("UIView.KeyframeAnimationOptions.calculationModeCubicPaced") }
    }
    @frozen public struct AutoresizingMask: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var flexibleLeftMargin: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleLeftMargin") }
        public static var flexibleWidth: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleWidth") }
        public static var flexibleRightMargin: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleRightMargin") }
        public static var flexibleTopMargin: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleTopMargin") }
        public static var flexibleHeight: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleHeight") }
        public static var flexibleBottomMargin: UIView.AutoresizingMask { nashiUnimplemented("UIView.AutoresizingMask.flexibleBottomMargin") }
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
open class UIWindow: UIView {}
