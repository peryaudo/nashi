// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md. What is left out is in
// docs/known-gaps/UIKit/UIScrollView.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIScrollViewDelegate)
public protocol UIScrollViewDelegate: NSObjectProtocol {}

@MainActor
@objc(UIScrollView)
open class UIScrollView: UIView {
    /// Not retained (docs/spec/UIKit/UIScrollView.md, D18).
    open var delegate: (any UIScrollViewDelegate)? {
        get { nashiUnimplemented("UIScrollView.delegate") }
        set { nashiUnimplemented("UIScrollView.delegate") }
    }
    open var contentSize: CGSize {
        get { nashiUnimplemented("UIScrollView.contentSize") }
        set { nashiUnimplemented("UIScrollView.contentSize") }
    }
    open var contentOffset: CGPoint {
        get { nashiUnimplemented("UIScrollView.contentOffset") }
        set { nashiUnimplemented("UIScrollView.contentOffset") }
    }
    open func setContentOffset(_ contentOffset: CGPoint, animated: Bool) { nashiUnimplemented("UIScrollView.setContentOffset(_:animated:)") }
    open var adjustedContentInset: UIEdgeInsets { nashiUnimplemented("UIScrollView.adjustedContentInset") }
    open var contentInset: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.contentInset") }
        set { nashiUnimplemented("UIScrollView.contentInset") }
    }
    open var contentInsetAdjustmentBehavior: UIScrollView.ContentInsetAdjustmentBehavior {
        get { nashiUnimplemented("UIScrollView.contentInsetAdjustmentBehavior") }
        set { nashiUnimplemented("UIScrollView.contentInsetAdjustmentBehavior") }
    }
    open func adjustedContentInsetDidChange() { nashiUnimplemented("UIScrollView.adjustedContentInsetDidChange()") }
    open var isScrollEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isScrollEnabled") }
        set { nashiUnimplemented("UIScrollView.isScrollEnabled") }
    }
    open var isDirectionalLockEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isDirectionalLockEnabled") }
        set { nashiUnimplemented("UIScrollView.isDirectionalLockEnabled") }
    }
    open var isPagingEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isPagingEnabled") }
        set { nashiUnimplemented("UIScrollView.isPagingEnabled") }
    }
    open var scrollsToTop: Bool {
        get { nashiUnimplemented("UIScrollView.scrollsToTop") }
        set { nashiUnimplemented("UIScrollView.scrollsToTop") }
    }
    open var bounces: Bool {
        get { nashiUnimplemented("UIScrollView.bounces") }
        set { nashiUnimplemented("UIScrollView.bounces") }
    }
    open var bouncesHorizontally: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesHorizontally") }
        set { nashiUnimplemented("UIScrollView.bouncesHorizontally") }
    }
    open var bouncesVertically: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesVertically") }
        set { nashiUnimplemented("UIScrollView.bouncesVertically") }
    }
    open var alwaysBounceVertical: Bool {
        get { nashiUnimplemented("UIScrollView.alwaysBounceVertical") }
        set { nashiUnimplemented("UIScrollView.alwaysBounceVertical") }
    }
    open var alwaysBounceHorizontal: Bool {
        get { nashiUnimplemented("UIScrollView.alwaysBounceHorizontal") }
        set { nashiUnimplemented("UIScrollView.alwaysBounceHorizontal") }
    }
    open var isTracking: Bool { nashiUnimplemented("UIScrollView.isTracking") }
    open var isDragging: Bool { nashiUnimplemented("UIScrollView.isDragging") }
    open var isDecelerating: Bool { nashiUnimplemented("UIScrollView.isDecelerating") }
    open var isScrollAnimating: Bool { nashiUnimplemented("UIScrollView.isScrollAnimating") }
    open func stopScrollingAndZooming() { nashiUnimplemented("UIScrollView.stopScrollingAndZooming()") }
    open var decelerationRate: UIScrollView.DecelerationRate {
        get { nashiUnimplemented("UIScrollView.decelerationRate") }
        set { nashiUnimplemented("UIScrollView.decelerationRate") }
    }
    open var indicatorStyle: UIScrollView.IndicatorStyle {
        get { nashiUnimplemented("UIScrollView.indicatorStyle") }
        set { nashiUnimplemented("UIScrollView.indicatorStyle") }
    }
    open var showsHorizontalScrollIndicator: Bool {
        get { nashiUnimplemented("UIScrollView.showsHorizontalScrollIndicator") }
        set { nashiUnimplemented("UIScrollView.showsHorizontalScrollIndicator") }
    }
    open var showsVerticalScrollIndicator: Bool {
        get { nashiUnimplemented("UIScrollView.showsVerticalScrollIndicator") }
        set { nashiUnimplemented("UIScrollView.showsVerticalScrollIndicator") }
    }
    open var horizontalScrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.horizontalScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.horizontalScrollIndicatorInsets") }
    }
    open var verticalScrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.verticalScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.verticalScrollIndicatorInsets") }
    }
    open var automaticallyAdjustsScrollIndicatorInsets: Bool {
        get { nashiUnimplemented("UIScrollView.automaticallyAdjustsScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.automaticallyAdjustsScrollIndicatorInsets") }
    }
    open func flashScrollIndicators() { nashiUnimplemented("UIScrollView.flashScrollIndicators()") }
    open func withScrollIndicatorsShown(forContentOffsetChanges changes: () -> Void) { nashiUnimplemented("UIScrollView.withScrollIndicatorsShown(forContentOffsetChanges:)") }
    open func scrollRectToVisible(_ rect: CGRect, animated: Bool) { nashiUnimplemented("UIScrollView.scrollRectToVisible(_:animated:)") }
    open func touchesShouldCancel(in view: UIView) -> Bool { nashiUnimplemented("UIScrollView.touchesShouldCancel(in:)") }
    open var canCancelContentTouches: Bool {
        get { nashiUnimplemented("UIScrollView.canCancelContentTouches") }
        set { nashiUnimplemented("UIScrollView.canCancelContentTouches") }
    }
    open var delaysContentTouches: Bool {
        get { nashiUnimplemented("UIScrollView.delaysContentTouches") }
        set { nashiUnimplemented("UIScrollView.delaysContentTouches") }
    }
    open func zoom(to rect: CGRect, animated: Bool) { nashiUnimplemented("UIScrollView.zoom(to:animated:)") }
    open var zoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.zoomScale") }
        set { nashiUnimplemented("UIScrollView.zoomScale") }
    }
    open func setZoomScale(_ scale: CGFloat, animated: Bool) { nashiUnimplemented("UIScrollView.setZoomScale(_:animated:)") }
    open var maximumZoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.maximumZoomScale") }
        set { nashiUnimplemented("UIScrollView.maximumZoomScale") }
    }
    open var minimumZoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.minimumZoomScale") }
        set { nashiUnimplemented("UIScrollView.minimumZoomScale") }
    }
    open var isZoomBouncing: Bool { nashiUnimplemented("UIScrollView.isZoomBouncing") }
    open var isZooming: Bool { nashiUnimplemented("UIScrollView.isZooming") }
    open var isZoomAnimating: Bool { nashiUnimplemented("UIScrollView.isZoomAnimating") }
    open var bouncesZoom: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesZoom") }
        set { nashiUnimplemented("UIScrollView.bouncesZoom") }
    }
    open var keyboardDismissMode: UIScrollView.KeyboardDismissMode {
        get { nashiUnimplemented("UIScrollView.keyboardDismissMode") }
        set { nashiUnimplemented("UIScrollView.keyboardDismissMode") }
    }
    open var indexDisplayMode: UIScrollView.IndexDisplayMode {
        get { nashiUnimplemented("UIScrollView.indexDisplayMode") }
        set { nashiUnimplemented("UIScrollView.indexDisplayMode") }
    }
    open var contentAlignmentPoint: CGPoint {
        get { nashiUnimplemented("UIScrollView.contentAlignmentPoint") }
        set { nashiUnimplemented("UIScrollView.contentAlignmentPoint") }
    }
    open var transfersHorizontalScrollingToParent: Bool {
        get { nashiUnimplemented("UIScrollView.transfersHorizontalScrollingToParent") }
        set { nashiUnimplemented("UIScrollView.transfersHorizontalScrollingToParent") }
    }
    open var transfersVerticalScrollingToParent: Bool {
        get { nashiUnimplemented("UIScrollView.transfersVerticalScrollingToParent") }
        set { nashiUnimplemented("UIScrollView.transfersVerticalScrollingToParent") }
    }
    open var scrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.scrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.scrollIndicatorInsets") }
    }
    open var allowsKeyboardScrolling: Bool {
        get { nashiUnimplemented("UIScrollView.allowsKeyboardScrolling") }
        set { nashiUnimplemented("UIScrollView.allowsKeyboardScrolling") }
    }

    public enum ContentInsetAdjustmentBehavior: RawRepresentable, Hashable, Sendable {
        case always
        case automatic
        case never
        case scrollableAxes
        public init?(rawValue: Int) { nashiUnimplemented("UIScrollView.ContentInsetAdjustmentBehavior.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIScrollView.ContentInsetAdjustmentBehavior.rawValue") }
    }

    public struct DecelerationRate: RawRepresentable, Hashable, Sendable {
        public init(rawValue: CGFloat) { nashiUnimplemented("UIScrollView.DecelerationRate.init(rawValue:)") }
        public var rawValue: CGFloat { nashiUnimplemented("UIScrollView.DecelerationRate.rawValue") }
        public static var normal: UIScrollView.DecelerationRate { nashiUnimplemented("UIScrollView.DecelerationRate.normal") }
        public static var fast: UIScrollView.DecelerationRate { nashiUnimplemented("UIScrollView.DecelerationRate.fast") }
    }

    public enum IndicatorStyle: RawRepresentable, Hashable, Sendable {
        case `default`
        case black
        case white
        public init?(rawValue: Int) { nashiUnimplemented("UIScrollView.IndicatorStyle.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIScrollView.IndicatorStyle.rawValue") }
    }

    public enum KeyboardDismissMode: RawRepresentable, Hashable, Sendable {
        case none
        case onDrag
        case interactive
        case onDragWithAccessory
        case interactiveWithAccessory
        public init?(rawValue: Int) { nashiUnimplemented("UIScrollView.KeyboardDismissMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIScrollView.KeyboardDismissMode.rawValue") }
    }

    public enum IndexDisplayMode: RawRepresentable, Hashable, Sendable {
        case automatic
        case alwaysHidden
        public init?(rawValue: Int) { nashiUnimplemented("UIScrollView.IndexDisplayMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIScrollView.IndexDisplayMode.rawValue") }
    }
}
