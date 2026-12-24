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
    private let bar: UINavigationBar
    // A hosting framework places its own bar; a later layout keeps that place.
    fileprivate var hostPlacesBar = false
    private weak var displayed: UIViewController?
    private var preparing = false
    internal private(set) var managingTopAppearance = false
    private var removedDisplayed: UIViewController?
    private weak var newlyAddedTop: UIViewController?
    private var pendingAnimated = false
    private var stackGeneration = 0
    private var notifyingRemoval: Set<ObjectIdentifier> = []
    private var repositionedRemoval = false

    public init(rootViewController: UIViewController) {
        bar = UINavigationBar(frame: .zero)
        super.init(nibName: nil, bundle: nil)
        pushViewController(rootViewController, animated: false)
    }
    public init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) { nashiUnimplemented("UINavigationController.init(navigationBarClass:toolbarClass:)") }
    public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        bar = UINavigationBar(frame: .zero)
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    internal init(navigationBar: UINavigationBar) {
        bar = navigationBar
        super.init(nibName: nil, bundle: nil)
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
        stackGeneration += 1
        let generation = stackGeneration
        if old.last !== viewControllers.last {
            newlyAddedTop = viewControllers.last.flatMap { top in old.contains(where: { $0 === top }) ? nil : top }
        }
        let isPop = viewControllers.count <= old.count && zip(viewControllers, old).allSatisfy { $0 === $1 }
        let retainedTop = viewControllers.last.map { top in old.contains { $0 === top } } ?? false
        pendingAnimated = animated
        repositionedRemoval = animated && !isPop && retainedTop
        stack = viewControllers
        if let removedDisplayed, stack.contains(where: { $0 === removedDisplayed }) {
            self.removedDisplayed = nil
        }
        for child in children where !stack.contains(where: { $0 === child }) {
            guard generation == stackGeneration else { return }
            let identity = ObjectIdentifier(child)
            if notifyingRemoval.insert(identity).inserted {
                child.willMove(toParent: nil)
                notifyingRemoval.remove(identity)
            }
            guard generation == stackGeneration else { return }
            if child === displayed, viewIfLoaded?.window != nil {
                if !repositionedRemoval { child.detachNavigationChild() }
                removedDisplayed = child
            } else {
                if child === displayed { displayed = nil }
                child.viewIfLoaded?.removeFromSuperview()
                guard generation == stackGeneration else { return }
                child.removeFromParent()
                guard generation == stackGeneration else { return }
            }
        }
        for child in viewControllers where child.parent !== self {
            guard generation == stackGeneration else { return }
            addChild(child)
            guard generation == stackGeneration else {
                if child.parent === self && !stack.contains(where: { $0 === child }) {
                    child.willMove(toParent: nil)
                    if child.parent === self && !stack.contains(where: { $0 === child }) {
                        child.removeFromParent()
                    }
                }
                return
            }
            if appeared && child !== stack.last { child.didMove(toParent: self) }
            guard generation == stackGeneration else { return }
        }
        let retainedRemoval = removedDisplayed.flatMap { $0.parent === self ? $0 : nil }
        reorderNavigationChildren(retainedRemoval.map { [$0] + stack } ?? stack)
        bar.updateItems(stack.map(\.navigationItem))
        guard generation == stackGeneration else { return }
        if appeared && animated && viewIfLoaded?.window != nil {
            prepareTopView()
            viewIfLoaded?.layoutIfNeeded()
        } else if viewIfLoaded?.window != nil {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated {
                    self?.prepareTopView()
                    self?.viewIfLoaded?.layoutIfNeeded()
                }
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
            let previous = displayed
            if !appeared, let previous, previous.hasStartedNavigationAppearance, !hasTransferredView(previous) {
                managingTopAppearance = true
                previous.interruptInitialNavigationAppearance()
                if let previousView = previous.viewIfLoaded, previousView.superview === view {
                    previousView.removeFromSuperview()
                }
                managingTopAppearance = false
                displayed = nil
                continue
            }
            let next = topViewController
            let returning = next?.hasCompletedNavigationAppearance == true
            let content = next?.view
            guard next === topViewController else { continue }
            let outgoing = previous.flatMap { hasTransferredView($0) ? nil : $0 }
            let removing = previous != nil && previous === removedDisplayed
            let transition = appeared && viewIfLoaded?.window != nil
            let animated = pendingAnimated
            let repositioning = removing && repositionedRemoval
            pendingAnimated = false
            repositionedRemoval = false
            managingTopAppearance = transition
            displayed = next
            if transition {
                if repositioning { outgoing?.didMove(toParent: self) }
                outgoing?.navigationWillDisappear(from: self, removing: removing, movingOut: removing && !repositioning, animated: animated)
                next?.navigationWillAppear(moving: next === newlyAddedTop, animated: animated)
            }
            if let content {
                content.frame = view.bounds
                // A presented search takes the bar away; the top view still goes under what it shows.
                if bar.superview === view { view.insertSubview(content, belowSubview: bar) }
                else { view.insertSubview(content, at: 0) }
            }
            if let previousView = previous?.viewIfLoaded, previousView.superview === view {
                previousView.removeFromSuperview()
            }
            if removing {
                if repositioning, previous?.parent === self { previous?.detachNavigationChild() }
                if removedDisplayed === previous { removedDisplayed = nil }
            }
            layoutNavigation()
            if transition {
                if returning || animated { next?.navigationIsAppearing(animated: animated) }
                if animated { next?.viewIfLoaded?.layoutIfNeeded() }
                if let outgoing {
                    outgoing.navigationDidDisappear(removing: removing, movingOut: removing && !repositioning, animated: animated)
                } else if removing, let previous, previous.parent == nil {
                    previous.didMove(toParent: nil)
                }
                if !returning && !animated { next?.navigationIsAppearing(animated: false) }
                next?.navigationDidAppear(animated: animated)
            } else if removing, let previous, previous.parent == nil {
                previous.didMove(toParent: nil)
            }
            managingTopAppearance = false
        }
        layoutNavigation()
    }
    private func hasTransferredView(_ controller: UIViewController) -> Bool {
        if let superview = controller.viewIfLoaded?.superview, superview !== view { return true }
        return false
    }
    internal func layoutNavigation() {
        guard let root = viewIfLoaded else { return }
        let height: CGFloat = root.window == nil ? 44 : 54
        let top = InterfaceGeometry.navigationBarTop(safeTop: root.safeAreaInsets.top)
        if !hostPlacesBar || bar.frame.isEmpty {
            bar.frame = CGRect(x: 0, y: top, width: root.bounds.width, height: height + (bar.usesLargeTitle ? 52 : 0))
        }
        if let content = displayed?.viewIfLoaded, content.frame != root.bounds { content.frame = root.bounds }
        bar.setNeedsLayout()
        displayed?.viewIfLoaded?.refreshSafeArea()
    }
    internal func containsDisplayedController(_ controller: UIViewController) -> Bool { displayed === controller }
    internal var navigationContentInset: CGFloat {
        guard viewIfLoaded?.window != nil else { return 0 }
        return bar.frame.maxY
    }
    open var interactivePopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactivePopGestureRecognizer") }
    open var interactiveContentPopGestureRecognizer: UIGestureRecognizer? { nashiUnimplemented("UINavigationController.interactiveContentPopGestureRecognizer") }
    open var navigationBar: UINavigationBar { loadViewIfNeeded(); return bar }
    // SwiftUI hides the bar of the controller it hosts; no setter of UIKit hides one here.
    internal var hostedBarHidden = false
    open var isNavigationBarHidden: Bool {
        get { hostedBarHidden }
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

    @frozen public struct Operation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let none = Self(rawValue: 0)!
        public static let push = Self(rawValue: 1)!
        public static let pop = Self(rawValue: 2)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }
}

// Nashi-owned Swift ABI entry point for the hosted navigation bar in SwiftUI.
@_silgen_name("_NashiSetHostedNavigationBarHidden")
@usableFromInline
@MainActor internal func nashiSetHostedNavigationBarHidden(_ controller: UINavigationController, _ hidden: Bool) {
    controller.hostedBarHidden = hidden
}

@_silgen_name("_NashiMakeHostedNavigationController")
@usableFromInline
@MainActor
internal func nashiMakeHostedNavigationController(_ bar: UINavigationBar) -> UINavigationController {
    bar.usesRecordedDarkBackMark()
    let controller = UINavigationController(navigationBar: bar)
    controller.hostPlacesBar = true
    return controller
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
