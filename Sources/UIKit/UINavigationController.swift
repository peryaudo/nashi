// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UINavigationControllerDelegate)
public protocol UINavigationControllerDelegate: NSObjectProtocol {}

@MainActor
@objc(UINavigationController)
open class UINavigationController: UIViewController {
    public init(rootViewController: UIViewController) { nashiUnimplemented("UINavigationController.init(rootViewController:)") }
    public init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) { nashiUnimplemented("UINavigationController.init(navigationBarClass:toolbarClass:)") }
    public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) { nashiUnimplemented("UINavigationController.init(nibName:bundle:)") }
    public required init?(coder aDecoder: NSCoder) { nashiUnimplemented("UINavigationController.init(coder:)") }
    open override func loadView() { nashiUnimplemented("UINavigationController.loadView()") }
    /// Not retained: the page declares it weak.
    open var delegate: (any UINavigationControllerDelegate)? {
        get { nashiUnimplemented("UINavigationController.delegate") }
        set { nashiUnimplemented("UINavigationController.delegate") }
    }
    open var topViewController: UIViewController? { nashiUnimplemented("UINavigationController.topViewController") }
    open var visibleViewController: UIViewController? { nashiUnimplemented("UINavigationController.visibleViewController") }
    open var viewControllers: [UIViewController] {
        get { nashiUnimplemented("UINavigationController.viewControllers") }
        set { nashiUnimplemented("UINavigationController.viewControllers") }
    }
    open func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) { nashiUnimplemented("UINavigationController.setViewControllers(_:animated:)") }
    open func pushViewController(_ viewController: UIViewController, animated: Bool) { nashiUnimplemented("UINavigationController.pushViewController(_:animated:)") }
    @discardableResult
    open func popViewController(animated: Bool) -> UIViewController? { nashiUnimplemented("UINavigationController.popViewController(animated:)") }
    @discardableResult
    open func popToRootViewController(animated: Bool) -> [UIViewController]? { nashiUnimplemented("UINavigationController.popToRootViewController(animated:)") }
    @discardableResult
    open func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? { nashiUnimplemented("UINavigationController.popToViewController(_:animated:)") }
    open override func show(_ vc: UIViewController, sender: Any?) { nashiUnimplemented("UINavigationController.show(_:sender:)") }
    open var interactivePopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactivePopGestureRecognizer") }
    open var interactiveContentPopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactiveContentPopGestureRecognizer") }
    open var navigationBar: UINavigationBar { nashiUnimplemented("UINavigationController.navigationBar") }
    open var isNavigationBarHidden: Bool {
        get { nashiUnimplemented("UINavigationController.isNavigationBarHidden") }
        set { nashiUnimplemented("UINavigationController.isNavigationBarHidden") }
    }
    open func setNavigationBarHidden(_ hidden: Bool, animated: Bool) { nashiUnimplemented("UINavigationController.setNavigationBarHidden(_:animated:)") }
    open var isToolbarHidden: Bool {
        get { nashiUnimplemented("UINavigationController.isToolbarHidden") }
        set { nashiUnimplemented("UINavigationController.isToolbarHidden") }
    }
    open func setToolbarHidden(_ hidden: Bool, animated: Bool) { nashiUnimplemented("UINavigationController.setToolbarHidden(_:animated:)") }
    open class var hideShowBarDuration: CGFloat { nashiUnimplemented("UINavigationController.hideShowBarDuration") }
    open var hidesBarsOnTap: Bool {
        get { nashiUnimplemented("UINavigationController.hidesBarsOnTap") }
        set { nashiUnimplemented("UINavigationController.hidesBarsOnTap") }
    }
    open var hidesBarsOnSwipe: Bool {
        get { nashiUnimplemented("UINavigationController.hidesBarsOnSwipe") }
        set { nashiUnimplemented("UINavigationController.hidesBarsOnSwipe") }
    }
    open var hidesBarsWhenVerticallyCompact: Bool {
        get { nashiUnimplemented("UINavigationController.hidesBarsWhenVerticallyCompact") }
        set { nashiUnimplemented("UINavigationController.hidesBarsWhenVerticallyCompact") }
    }
    open var hidesBarsWhenKeyboardAppears: Bool {
        get { nashiUnimplemented("UINavigationController.hidesBarsWhenKeyboardAppears") }
        set { nashiUnimplemented("UINavigationController.hidesBarsWhenKeyboardAppears") }
    }
    open var barHideOnTapGestureRecognizer: UITapGestureRecognizer { nashiUnimplemented("UINavigationController.barHideOnTapGestureRecognizer") }

    public enum Operation: RawRepresentable, Hashable, Sendable {
        case none
        case push
        case pop
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationController.Operation.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationController.Operation.rawValue") }
    }
}
