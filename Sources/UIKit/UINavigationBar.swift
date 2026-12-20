// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UINavigationBar)
open class UINavigationBar: UIView {
    public override init(frame: CGRect) { nashiUnimplemented("UINavigationBar.init(frame:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UINavigationBar.init(coder:)") }
    open override func layoutSubviews() { nashiUnimplemented("UINavigationBar.layoutSubviews()") }
    open func pushItem(_ item: UINavigationItem, animated: Bool) { nashiUnimplemented("UINavigationBar.pushItem(_:animated:)") }
    @discardableResult
    open func popItem(animated: Bool) -> UINavigationItem? { nashiUnimplemented("UINavigationBar.popItem(animated:)") }
    open func setItems(_ items: [UINavigationItem]?, animated: Bool) { nashiUnimplemented("UINavigationBar.setItems(_:animated:)") }
    open var items: [UINavigationItem]? {
        get { nashiUnimplemented("UINavigationBar.items") }
        set { nashiUnimplemented("UINavigationBar.items") }
    }
    open var topItem: UINavigationItem? { nashiUnimplemented("UINavigationBar.topItem") }
    open var backItem: UINavigationItem? { nashiUnimplemented("UINavigationBar.backItem") }
    open var prefersLargeTitles: Bool {
        get { nashiUnimplemented("UINavigationBar.prefersLargeTitles") }
        set { nashiUnimplemented("UINavigationBar.prefersLargeTitles") }
    }
    open var isTranslucent: Bool {
        get { nashiUnimplemented("UINavigationBar.isTranslucent") }
        set { nashiUnimplemented("UINavigationBar.isTranslucent") }
    }
    open var currentNSToolbarSection: UINavigationBar.NSToolbarSection { nashiUnimplemented("UINavigationBar.currentNSToolbarSection") }
    open var titleTextAttributes: [NSAttributedString.Key: Any]? {
        get { nashiUnimplemented("UINavigationBar.titleTextAttributes") }
        set { nashiUnimplemented("UINavigationBar.titleTextAttributes") }
    }
    open var largeTitleTextAttributes: [NSAttributedString.Key: Any]? {
        get { nashiUnimplemented("UINavigationBar.largeTitleTextAttributes") }
        set { nashiUnimplemented("UINavigationBar.largeTitleTextAttributes") }
    }
    open var barTintColor: UIColor? {
        get { nashiUnimplemented("UINavigationBar.barTintColor") }
        set { nashiUnimplemented("UINavigationBar.barTintColor") }
    }
    open var backIndicatorImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.backIndicatorImage") }
        set { nashiUnimplemented("UINavigationBar.backIndicatorImage") }
    }
    open var backIndicatorTransitionMaskImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.backIndicatorTransitionMaskImage") }
        set { nashiUnimplemented("UINavigationBar.backIndicatorTransitionMaskImage") }
    }
    open var shadowImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.shadowImage") }
        set { nashiUnimplemented("UINavigationBar.shadowImage") }
    }

    public enum NSToolbarSection: RawRepresentable, Hashable, Sendable {
        case none
        case sidebar
        case supplementary
        case content
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationBar.NSToolbarSection.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationBar.NSToolbarSection.rawValue") }
    }
}
