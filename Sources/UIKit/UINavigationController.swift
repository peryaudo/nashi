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
    private var stack: [UIViewController] = []
    private let bar = UINavigationBar(frame: .zero)
    private weak var displayed: UIViewController?
    private var preparing = false
    private var removedDisplayed: UIViewController?

    public init(rootViewController: UIViewController) {
        super.init(nibName: nil, bundle: nil)
        pushViewController(rootViewController, animated: false)
    }
    public init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) { nashiUnimplemented("UINavigationController.init(navigationBarClass:toolbarClass:)") }
    public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    public required init?(coder aDecoder: NSCoder) { nashiUnimplemented("UINavigationController.init(coder:)") }
    open override func loadView() {
        guard nibName == nil else { nashiUnimplemented("UINavigationController.loadView()") }
        let root = NavigationRootView(frame: UIScreen.main.bounds)
        root.controller = self
        root.initialAutoresizingMask = [.flexibleWidth, .flexibleHeight]
        view = root
        bar.owner = self
        root.addSubview(bar)
        bar.updateItems(stack.map(\.navigationItem))
    }
    open weak var delegate: (any UINavigationControllerDelegate)?
    open var topViewController: UIViewController? { stack.last }
    open var visibleViewController: UIViewController? {
        guard let presented = presentedViewController else { return topViewController }
        return (presented as? UINavigationController)?.topViewController ?? presented
    }
    open var viewControllers: [UIViewController] {
        get { stack }
        set { setViewControllers(newValue, animated: false) }
    }
    open func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        precondition(Set(viewControllers.map(ObjectIdentifier.init)).count == viewControllers.count)
        let old = stack
        stack = viewControllers
        for child in old where !stack.contains(where: { $0 === child }) {
            child.willMove(toParent: nil)
            if child === displayed, viewIfLoaded?.window != nil {
                child.detachNavigationChild()
                removedDisplayed = child
            } else {
                child.viewIfLoaded?.removeFromSuperview()
                child.removeFromParent()
            }
        }
        for child in stack where child.parent !== self { addChild(child) }
        reorderNavigationChildren(stack)
        bar.updateItems(stack.map(\.navigationItem))
        if viewIfLoaded?.window != nil {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.prepareTopView() }
            }
        }
        viewIfLoaded?.setNeedsLayout()
    }
    open func pushViewController(_ viewController: UIViewController, animated: Bool) {
        precondition(!(viewController is UINavigationController))
        precondition(!stack.contains(where: { $0 === viewController }))
        loadViewIfNeeded()
        setViewControllers(stack + [viewController], animated: animated)
    }
    @discardableResult
    open func popViewController(animated: Bool) -> UIViewController? {
        guard stack.count > 1, let last = stack.last else { return nil }
        setViewControllers(Array(stack.dropLast()), animated: animated)
        return last
    }
    @discardableResult
    open func popToRootViewController(animated: Bool) -> [UIViewController]? {
        guard let root = stack.first else { return nil }
        return popToViewController(root, animated: animated)
    }
    @discardableResult
    open func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        guard let index = stack.firstIndex(where: { $0 === viewController }), index < stack.count - 1 else { return nil }
        let removed = Array(stack[(index + 1)...])
        setViewControllers(Array(stack[...index]), animated: animated)
        return removed
    }
    open override func show(_ vc: UIViewController, sender: Any?) { pushViewController(vc, animated: true) }

    internal func prepareTopView() {
        guard !preparing else { return }
        preparing = true
        defer { preparing = false }
        if removedDisplayed === topViewController { removedDisplayed = nil }
        while displayed !== topViewController {
            displayed?.viewIfLoaded?.removeFromSuperview()
            if let removedDisplayed {
                self.removedDisplayed = nil
                removedDisplayed.didMove(toParent: nil)
            }
            displayed = topViewController
            if let child = displayed {
                let content = child.view!
                guard child === topViewController else { continue }
                content.frame = view.bounds
                view.insertSubview(content, belowSubview: bar)
            }
        }
        layoutNavigation()
    }
    internal func layoutNavigation() {
        guard let root = viewIfLoaded else { return }
        let height: CGFloat = root.window == nil ? 44 : 54
        let top = max(root.safeAreaInsets.top, 10)
        bar.frame = CGRect(x: 0, y: top, width: root.bounds.width, height: height + (bar.usesLargeTitle ? 52 : 0))
        displayed?.viewIfLoaded?.frame = root.bounds
        bar.setNeedsLayout()
        displayed?.viewIfLoaded?.refreshSafeArea()
    }
    internal var navigationContentInset: CGFloat {
        guard viewIfLoaded?.window != nil else { return 0 }
        return bar.frame.maxY
    }
    open var interactivePopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactivePopGestureRecognizer") }
    open var interactiveContentPopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactiveContentPopGestureRecognizer") }
    open var navigationBar: UINavigationBar { loadViewIfNeeded(); return bar }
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

    public enum Operation: Int, Hashable, Sendable {
        case none
        case push
        case pop
    }
}

@MainActor
private final class NavigationRootView: UIView {
    weak var controller: UINavigationController?
    override func layoutSubviews() {
        controller?.prepareTopView()
    }
    override func safeAreaInsetsDidChange() { controller?.layoutNavigation(); setNeedsLayout() }
    override func didMoveToWindow() { controller?.layoutNavigation() }
}
