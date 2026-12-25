// SPDX-License-Identifier: Apache-2.0

// The view controller as far as the launch of an app needs it (docs/spec/UIKit/AppLaunch.md).
import Foundation
import CoreGraphics
import NashiUIKitTypes
internal import NashiRuntime

@MainActor
@objc(UIViewController)
open class UIViewController: UIResponder, @preconcurrency NSCoding, NSExtensionRequestHandling {
    private let configuredNibName: String?
    private let configuredNibBundle: Bundle?
    private var loadedView: UIView?
    private weak var container: UIViewController?
    private var contained: [UIViewController] = []
    private weak var presenter: UIViewController?
    private var presented: UIViewController?
    private var presenting = false
    private var presentationInProgress = false
    private var presentationGeneration = 0
    private var dismissing = false
    private var dismissalPending = false
    private var dismissalGeneration = 0
    private var hasCompletedPresentation = false
    private var appearance: (appearing: Bool, animated: Bool)?
    private var appearanceDepth = 0
    internal private(set) var appeared = false
    private var hasCompletedAppearance = false
    private var awaitingMove = false
    private weak var navigationDuringRemoval: UINavigationController?
    private var awaitingRemoval = false
    private var pendingAttachmentAppearance: (moving: Bool, laidOut: Bool, forwarded: Bool)?
    private var attachmentAppearanceRoot = false
    private var appearanceStarting = false
    internal weak var rootPresentationWindow: UIWindow?
    internal var isStartingRootAppearance: Bool { appearanceStarting }
    internal func resetRootAppearance() { appeared = false }
    private var isAppearingSent = false
    private var pendingDetachmentAppearance: (moving: Bool, interrupted: Bool, movingIn: Bool)?
    private weak var detachmentHost: UIViewController?
    private var attachmentGeneration = 0
    private var suspendedForwardedAppearance: Bool?
    private var needsLayoutAfterInterruptedChildAppearance = false

    public init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        configuredNibName = nibNameOrNil
        configuredNibBundle = nibBundleOrNil
        super.init()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIViewController.init(coder:)") }
    public convenience override init() { self.init(nibName: nil, bundle: nil) }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIViewController.encode(with:)") }

    // Memo Q20–Q25: only lazy loading invokes viewDidLoad.
    open var view: UIView! {
        get {
            loadViewIfNeeded()
            return loadedView
        }
        set {
            loadedView?.owningController = nil
            loadedView = newValue
            newValue?.owningController = self
        }
    }
    open override var next: UIResponder? { loadedView?.superview }
    open var viewIfLoaded: UIView? { loadedView }
    open var isViewLoaded: Bool { loadedView != nil }
    open func loadView() {
        guard nibName == nil else { nashiUnimplemented("UIViewController.loadView()") }
        let content = UIView(frame: UIScreen.main.bounds)
        content.initialAutoresizingMask = [.flexibleWidth, .flexibleHeight]
        view = content
    }
    open func loadViewIfNeeded() {
        guard loadedView == nil else { return }
        loadView()
        viewDidLoad()
    }
    // The loading and appearance machinery invokes these subclass hooks.
    open func viewDidLoad() { /* D25: loadViewIfNeeded delivers the callback. */ }
    open func viewWillAppear(_ animated: Bool) { /* D28: UIWindow drives appearance. */ }
    open func viewIsAppearing(_ animated: Bool) { /* D29: UIWindow drives appearance. */ }
    open func viewDidAppear(_ animated: Bool) { /* D28: UIWindow drives appearance. */ }
    open func viewWillLayoutSubviews() { /* D30: default callback does nothing. */ }
    open func viewDidLayoutSubviews() { /* D30: default callback does nothing. */ }

    // Declarations of docs/spec/UIKit/UIViewController.md.
    open var nibName: String? { configuredNibName }
    open var nibBundle: Bundle? { configuredNibBundle ?? .main }
    private var storedNavigationItem: UINavigationItem?
    open var title: String? { didSet { storedNavigationItem?.title = title } }
    // docs/spec/SwiftUI/EnvironmentActions.md: the view takes the style without an override of its own.
    open var overrideUserInterfaceStyle = UIUserInterfaceStyle.unspecified {
        didSet { if oldValue != overrideUserInterfaceStyle { viewIfLoaded?.userInterfaceStyleDidChange() } }
    }
    open var preferredContentSize: CGSize {
        get { nashiUnimplemented("UIViewController.preferredContentSize") }
        set { nashiUnimplemented("UIViewController.preferredContentSize") }
    }
    open func viewWillDisappear(_ animated: Bool) { /* D9: the appearance transition delivers this subclass callback. */ }
    open func viewDidDisappear(_ animated: Bool) { /* D9: the appearance transition delivers this subclass callback. */ }
    open var isBeingDismissed: Bool { dismissing }
    open var isBeingPresented: Bool { presenting }
    internal var movingOut = false
    internal var movingIn = false
    open var isMovingFromParent: Bool { movingOut }
    open var isMovingToParent: Bool { movingIn }
    open func updateProperties() { nashiUnimplemented("UIViewController.updateProperties()") }
    open func updatePropertiesIfNeeded() { nashiUnimplemented("UIViewController.updatePropertiesIfNeeded()") }
    open func setNeedsUpdateProperties() { nashiUnimplemented("UIViewController.setNeedsUpdateProperties()") }
    open var additionalSafeAreaInsets: UIEdgeInsets = .zero {
        didSet {
            guard oldValue != additionalSafeAreaInsets, let loadedView, loadedView.window != nil else { return }
            loadedView.refreshSafeAreaAfterAdditionalInsets()
            if appeared {
                RunLoop.main.perform { [weak self] in
                    MainActor.assumeIsolated {
                        guard let self, self.viewIfLoaded?.window != nil else { return }
                        self.viewIfLoaded?.layoutIfNeeded()
                    }
                }
            }
        }
    }
    open func viewSafeAreaInsetsDidChange() { /* D26: the root view delivers this subclass callback when its insets change. */ }
    open var viewRespectsSystemMinimumLayoutMargins: Bool {
        get { nashiUnimplemented("UIViewController.viewRespectsSystemMinimumLayoutMargins") }
        set { nashiUnimplemented("UIViewController.viewRespectsSystemMinimumLayoutMargins") }
    }
    open func viewLayoutMarginsDidChange() { nashiUnimplemented("UIViewController.viewLayoutMarginsDidChange()") }
    open var extendedLayoutIncludesOpaqueBars: Bool {
        get { nashiUnimplemented("UIViewController.extendedLayoutIncludesOpaqueBars") }
        set { nashiUnimplemented("UIViewController.extendedLayoutIncludesOpaqueBars") }
    }
    open func updateViewConstraints() { nashiUnimplemented("UIViewController.updateViewConstraints()") }
    open func setNeedsUpdateOfSupportedInterfaceOrientations() { InterfaceGeometry.setNeedsUpdate() }
    open var supportedInterfaceOrientations: UIInterfaceOrientationMask { .all }
    open var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { InterfaceGeometry.orientation }
    open func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        forwardTransition(to: size, with: coordinator)
    }
    open var prefersInterfaceOrientationLocked: Bool { nashiUnimplemented("UIViewController.prefersInterfaceOrientationLocked") }
    open func setNeedsUpdateOfPrefersInterfaceOrientationLocked() { nashiUnimplemented("UIViewController.setNeedsUpdateOfPrefersInterfaceOrientationLocked()") }
    open var childForInterfaceOrientationLock: UIViewController? { nashiUnimplemented("UIViewController.childForInterfaceOrientationLock") }
    open func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool { nashiUnimplemented("UIViewController.shouldPerformSegue(withIdentifier:sender:)") }
    open func performSegue(withIdentifier identifier: String, sender: Any?) { nashiUnimplemented("UIViewController.performSegue(withIdentifier:sender:)") }
    open func canPerformUnwindSegueAction(_ action: Selector, from fromViewController: UIViewController, sender: Any?) -> Bool { nashiUnimplemented("UIViewController.canPerformUnwindSegueAction(_:from:sender:)") }
    open func show(_ vc: UIViewController, sender: Any?) { nashiUnimplemented("UIViewController.show(_:sender:)") }
    open func showDetailViewController(_ vc: UIViewController, sender: Any?) { nashiUnimplemented("UIViewController.showDetailViewController(_:sender:)") }
    fileprivate var usesHostingSheetContainer = false
    // Set by a presentation and kept after it ends (docs/spec/UIKit/ElevatedLevel.md).
    internal private(set) var isPresentedElevated = false {
        didSet { if isPresentedElevated != oldValue { viewIfLoaded?.userInterfaceStyleDidChange() } }
    }
    internal func leavePresentationLevel() { isPresentedElevated = false }
    private var ownTraitOverrides = UITraitOverrides()
    public var traitOverrides: UITraitOverrides {
        get { ownTraitOverrides }
        set {
            ownTraitOverrides = newValue
            // The controller reads a written level at once, its view in a window at its next layout
            // (docs/spec/UIKit/ElevatedLevel.md, U9).
            if viewIfLoaded?.window == nil { applyTraitOverrides() } else { viewIfLoaded?.setNeedsLayout() }
        }
    }
    internal private(set) var levelForView: UIUserInterfaceLevel?
    internal func applyTraitOverrides() {
        guard levelForView != ownTraitOverrides.level else { return }
        levelForView = ownTraitOverrides.level
        viewIfLoaded?.userInterfaceStyleDidChange()
    }
    internal var coversPresenter: Bool { modalPresentationStyle == .fullScreen || modalPresentationStyle == .currentContext }
    private weak var presentationWindow: UIWindow?
    private weak var presentationRoot: UIViewController?
    private var modalContainer: UIView?
    private weak var dimmedView: UIView?
    private func takeDimmedView() -> UIView? {
        defer { dimmedView = nil }
        return dimmedView
    }
    // Sends client callbacks, so call it after the last presentation state write. One of
    // the earlier callbacks may have put up a sheet that dims the same view again.
    private func restoreTint(of view: UIView?) {
        if let view, presented?.dimmedView !== view { view.dimsTintForSheet = false }
    }
    private weak var previousSuperview: UIView?

    open func present(_ viewControllerToPresent: UIViewController, animated flag: Bool, completion: (() -> Void)? = nil) {
        let target = viewControllerToPresent
        precondition(self !== target && target.parent == nil, "Invalid presentation hierarchy")
        if let parent {
            // Below the root, a controller that defines a context would be covered alone.
            let style = target.modalPresentationStyle
            if definesPresentationContext && (style == .currentContext || style == .overCurrentContext) {
                nashiUnimplemented("UIViewController.present(_:animated:completion:)")
            }
            parent.present(target, animated: flag, completion: completion)
            return
        }
        guard presented == nil, target.presenter == nil else { return }
        loadViewIfNeeded()
        guard let window = viewIfLoaded?.window else { return }
        let root = window.rootViewController
        let style = target.modalPresentationStyle
        let isSheet = style == .formSheet || style == .pageSheet
        // With no context below them, the root and a presented controller are the current context
        // (docs/spec/UIKit/ElevatedLevel.md).
        let inContext = (style == .currentContext || style == .overCurrentContext) && (self === root || presenter != nil)
        guard isSheet || inContext || style == .fullScreen || style == .overFullScreen else {
            nashiUnimplemented("UIViewController.present(_:animated:completion:)")
        }
        let previousElevation = target.isPresentedElevated
        target.isPresentedElevated = style != .fullScreen && style != .overFullScreen
        if !isSheet { target.loadViewIfNeeded() }
        // Loading can run client code that takes the presentation slot or changes the hierarchy.
        guard presented == nil, target.presenter == nil, target.parent == nil, parent == nil,
              viewIfLoaded?.window === window, window.rootViewController === root else {
            if target.presenter == nil { target.isPresentedElevated = previousElevation }
            return
        }
        presented = target
        target.presenter = self
        target.presentationWindow = window
        target.presentationRoot = root
        let sourceSuperview = viewIfLoaded?.superview
        target.presentationGeneration += 1
        let generation = target.presentationGeneration
        target.presenting = true
        target.dismissing = false
        target.loadViewIfNeeded()
        RunLoop.main.perform { [weak self, weak target, weak sourceSuperview] in
            MainActor.assumeIsolated {
                guard let self, let target else { return }
                @MainActor func abandon() {
                    let container = target.modalContainer
                    self.presented = nil
                    target.presenter = nil
                    target.presenting = false
                    target.presentationInProgress = false
                    target.presentationWindow = nil
                    target.presentationRoot = nil
                    target.presentationGeneration += 1
                    target.dismissalPending = false
                    target.dismissing = false
                    target.modalContainer = nil
                    if let container {
                        container.removeFromSuperview()
                        if target.viewIfLoaded?.superview === container {
                            target.viewIfLoaded?.removeFromSuperview()
                        }
                    }
                    self.restoreTint(of: target.takeDimmedView())
                }
                @MainActor func current() -> Bool {
                    guard self.presented === target, target.presenter === self,
                          target.presentationGeneration == generation else { return false }
                    if window.rootViewController === root || window.isDisplacedPresentationRoot(root) { return true }
                    abandon()
                    return false
                }
                guard current() else { return }
                let full = target.coversPresenter
                if self.viewIfLoaded?.window !== window {
                    // P24: detaching the presenter does not cancel a queued presentation
                    // while its original presentation destination remains in the window.
                    guard let view = self.viewIfLoaded, view.window == nil,
                          let sourceSuperview, sourceSuperview === window || sourceSuperview.window === window else {
                        abandon()
                        return
                    }
                    target.presentationInProgress = true
                    if full {
                        sourceSuperview.addSubview(view)
                        guard current() else { return }
                        guard view.window === window else { abandon(); return }
                    }
                }
                target.presentationInProgress = true
                if full {
                    self.previousSuperview = self.view.superview
                    self.forwardWillDisappear(flag, whileCurrent: current)
                    guard current() else { return }
                }
                if !isSheet {
                    target.forwardWillAppear(flag, whileCurrent: current)
                    guard current() else { return }
                }
                // The sheet a context presentation is made in, whose place it takes.
                let within = inContext ? nashiSheetCard(self) as? WindowPresentationView : nil
                let outer = within?.superview as? WindowPresentationView ?? within
                let inSheet = outer?.restsAsSheet == true
                let overSheet = isSheet && (self.modalContainer as? WindowPresentationView)?.dimsBehindSheet == true
                let lowered = isSheet ? self.presenter != nil : inSheet && outer?.isLowered == true
                let frame = isSheet || inSheet ? InterfaceGeometry.sheetFrame(in: window, lowered: lowered) : window.bounds
                let hostingSheet = isSheet && target.usesHostingSheetContainer
                let wrapper = WindowPresentationView(frame: hostingSheet ? window.bounds : frame)
                target.modalContainer = wrapper
                var card = wrapper
                let destination: UIView
                if hostingSheet {
                    let container = WindowPresentationView(frame: frame)
                    wrapper.addSubview(container)
                    card = container
                    let outer = UIView(frame: container.bounds)
                    container.addSubview(outer)
                    let inner = UIView(frame: outer.bounds)
                    outer.addSubview(inner)
                    destination = inner
                } else {
                    destination = wrapper
                }
                if isSheet {
                    card.isSheetCard = true
                    card.backgroundColor = .systemBackground
                }
                target.view.frame = destination.bounds
                guard current() else { return }
                if !isSheet && !target.hasCompletedPresentation {
                    let top = window.isDisplacedPresentationRoot(root) ? 54 : window.safeAreaInsets.top
                    target.view.setSafeArea(UIEdgeInsets(top: top, left: 0, bottom: 0, right: 0))
                    guard current() else { return }
                }
                destination.addSubview(target.view)
                guard current() else { return }
                if isSheet {
                    target.forwardWillAppear(flag, whileCurrent: current)
                    guard current() else { return }
                }
                window.addSubview(wrapper)
                guard current() else { return }
                wrapper.restsAsSheet = isSheet || inSheet
                wrapper.isLowered = lowered
                if isSheet {
                    wrapper.coversSheet = overSheet
                    wrapper.dimsBehindSheet = true
                }
                if wrapper.restsAsSheet { card.cutSheetCorners() }
                if isSheet && self === root {
                    target.dimmedView = self.viewIfLoaded
                    self.viewIfLoaded?.dimsTintForSheet = true
                    guard current() else { return }
                }
                wrapper.refreshSafeArea()
                guard current() else { return }
                if flag && !isSheet && !target.hasCompletedPresentation {
                    var transitioningInsets = target.view.safeAreaInsets
                    transitioningInsets.top = 0
                    target.view.setSafeArea(transitioningInsets)
                    guard current() else { return }
                    wrapper.refreshSafeArea()
                    guard current() else { return }
                }
                @MainActor func finishPresentation() {
                    guard current() else { return }
                    if target.hasCompletedPresentation {
                        target.forwardIsAppearing(flag, whileCurrent: current)
                    } else {
                        target.forwardLayoutAppearance(flag, whileCurrent: current)
                    }
                    guard current() else { return }
                    if full { self.view.removeAsCovered() }
                    guard current() else { return }
                    target.forwardDidAppear(flag, whileCurrent: current)
                    guard current() else { return }
                    if full && !window.isDisplacedPresentationRoot(root) {
                        self.forwardDidDisappear(flag, whileCurrent: current)
                        guard current() else { return }
                    }
                    target.hasCompletedPresentation = true
                    target.presenting = false
                    target.presentationInProgress = false
                    InterfaceGeometry.setNeedsUpdate()
                    completion?()
                }
                if !window.deferDisplacedPresentation(root, completion: finishPresentation) { finishPresentation() }
            }
        }
    }
    internal var hasPresentationInProgress: Bool {
        presented?.presentationInProgress == true
    }
    // A17: complete the covered presenter's appearance before the replacement's didAppear.
    internal func beginDisplacedRootRemoval(container: UIView?) -> (() -> Void)? {
        guard let target = presented, target.presenter === self else { return nil }
        target.dismissalPending = false
        target.dismissalGeneration += 1
        target.dismissing = true
        let wasAppeared = target.appeared
        if wasAppeared { target.forwardWillDisappear(false) }
        if target.coversPresenter, !appeared, let destination = previousSuperview {
            forwardWillAppear(false)
            destination.addSubview(view)
            forwardIsAppearing(false)
            forwardDidAppear(false)
        }
        return {
            guard self.presented === target, target.presenter === self else { return }
            let rootAppeared = self.appeared
            if rootAppeared { self.forwardWillDisappear(false) }
            // A17: the root still has its superview during didDisappear, but no window.
            if let container { container.removeFromSuperview() }
            else { self.viewIfLoaded?.removeFromSuperview() }
            target.modalContainer?.removeFromSuperview()
            target.viewIfLoaded?.removeFromSuperview()
            target.modalContainer = nil
            self.presented = nil
            target.presenter = nil
            target.presentationInProgress = false
            target.presentationGeneration += 1
            let dimmed = target.takeDimmedView()
            if rootAppeared { self.forwardDidDisappear(false) }
            if wasAppeared { target.forwardDidDisappear(false) }
            target.dismissing = false
            target.presenting = false
            self.restoreTint(of: dimmed)
        }
    }
    open func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if let parent {
            parent.dismiss(animated: flag, completion: completion)
            return
        }
        guard let target = presented ?? (presenter == nil ? nil : self),
              let source = target.presenter else {
            completion?()
            return
        }
        guard !target.dismissing, !target.dismissalPending else { return }
        target.dismissalPending = true
        target.dismissalGeneration += 1
        let generation = target.dismissalGeneration
        if !target.presenting { target.dismissing = true }
        RunLoop.main.perform { [weak target, weak source] in
            MainActor.assumeIsolated {
                guard let target, let source else { return }
                if target.dismissalGeneration == generation, source.presented === target, target.presenter === source {
                    source.completeDismissal(of: target, animated: flag)
                }
                completion?()
            }
        }
    }
    // A16: root replacement first completes the outstanding presentation synchronously.
    internal func dismissPresentationsForRootReplacement() {
        guard let target = presented, !target.dismissing || target.dismissalPending else { return }
        completeDismissal(of: target, animated: false)
    }
    private func completeDismissal(of target: UIViewController, animated flag: Bool) {
        var descendants: [UIViewController] = []
        var next = target.presented
        while let controller = next {
            descendants.append(controller)
            next = controller.presented
        }
        // P14: uncover each full-screen presenter, even if its appearance is
        // immediately interrupted by the rest of the dismissal.
        var interrupted: [UIViewController] = []
        var disappearing: [UIViewController] = []
        var restoredSource = false
        for controller in descendants.reversed() + [target] {
            controller.dismissalPending = false
            controller.dismissalGeneration += 1
            controller.dismissing = true
            if controller.appeared || interrupted.contains(where: { $0 === controller }) {
                controller.forwardWillDisappear(flag)
                disappearing.append(controller)
            }
            if controller.coversPresenter, let presenter = controller.presenter, !presenter.appeared,
               let window = controller.presentationWindow, window.rootViewController === controller.presentationRoot,
               let destination = presenter.previousSuperview, destination === window || destination.window === window {
                presenter.forwardWillAppear(flag)
                guard window.rootViewController === controller.presentationRoot,
                      destination === window || destination.window === window else { continue }
                destination.addSubview(presenter.view)
                guard window.rootViewController === controller.presentationRoot else {
                    if presenter.viewIfLoaded?.superview === destination { presenter.viewIfLoaded?.removeFromSuperview() }
                    continue
                }
                presenter.forwardIsAppearing(flag)
                if presenter === self { restoredSource = true }
                else { interrupted.append(presenter) }
            }
        }
        for controller in [target] + descendants.reversed() {
            controller.modalContainer?.removeFromSuperview()
            controller.view.removeFromSuperview()
            controller.modalContainer = nil
        }
        func disconnect(_ controller: UIViewController) {
            controller.presenter?.presented = nil
            controller.presenter = nil
            controller.presentationInProgress = false
            controller.presentationGeneration += 1
        }
        func finish(_ controller: UIViewController) {
            controller.dismissing = true
            if disappearing.contains(where: { $0 === controller }) {
                controller.forwardDidDisappear(flag)
            }
            controller.dismissing = false
            controller.presenting = false
        }
        for controller in interrupted {
            disconnect(controller)
            finish(controller)
        }
        for controller in descendants.reversed() where !interrupted.contains(where: { $0 === controller }) {
            disconnect(controller)
            finish(controller)
        }
        let targetWasInterrupted = interrupted.contains(where: { $0 === target })
        if !targetWasInterrupted { disconnect(target) }
        let dimmed = target.takeDimmedView()
        if restoredSource, let window = target.presentationWindow, window.rootViewController === target.presentationRoot,
           viewIfLoaded?.window === window {
            forwardDidAppear(flag)
        }
        if !targetWasInterrupted { finish(target) }
        restoreTint(of: dimmed)
        InterfaceGeometry.setNeedsUpdate()
    }
    private var presentationStyle: UIModalPresentationStyle = .automatic
    open var modalPresentationStyle: UIModalPresentationStyle {
        get { presentationStyle == .automatic ? .formSheet : presentationStyle }
        set { presentationStyle = newValue }
    }
    open var isModalInPresentation = false
    open var definesPresentationContext = false
    open var providesPresentationContextTransitionStyle: Bool {
        get { nashiUnimplemented("UIViewController.providesPresentationContextTransitionStyle") }
        set { nashiUnimplemented("UIViewController.providesPresentationContextTransitionStyle") }
    }
    open var disablesAutomaticKeyboardDismissal: Bool { nashiUnimplemented("UIViewController.disablesAutomaticKeyboardDismissal") }
    nonisolated open class var showDetailTargetDidChangeNotification: NSNotification.Name { nashiUnimplemented("UIViewController.showDetailTargetDidChangeNotification") }
    open func targetViewController(forAction action: Selector, sender: Any?) -> UIViewController? { nashiUnimplemented("UIViewController.targetViewController(forAction:sender:)") }
    open var restoresFocusAfterTransition: Bool {
        get { nashiUnimplemented("UIViewController.restoresFocusAfterTransition") }
        set { nashiUnimplemented("UIViewController.restoresFocusAfterTransition") }
    }
    open func updateTraitsIfNeeded() { nashiUnimplemented("UIViewController.updateTraitsIfNeeded()") }
    open var children: [UIViewController] { contained }
    open func addChild(_ childController: UIViewController) {
        var ancestor: UIViewController? = self
        while let current = ancestor {
            precondition(current !== childController, "Containment must be acyclic")
            ancestor = current.parent
        }
        if childController.parent != nil {
            childController.willMove(toParent: nil)
            childController.removeFromParent()
        }
        contained.append(childController)
        childController.leavePresentationLevel()
        childController.container = self
        childController.awaitingMove = true
        childController.willMove(toParent: self)
    }
    internal var hasCompletedNavigationAppearance: Bool { hasCompletedAppearance }
    internal var hasStartedNavigationAppearance: Bool { appearanceStarting }
    internal func interruptInitialNavigationAppearance() {
        if awaitingMove { didMove(toParent: parent) }
        forwardIsAppearing(false)
        movingOut = true
        forwardWillDisappear(false)
        viewDidDisappear(false)
        movingOut = false
        for child in appearanceChildren { child.forwardDidDisappear(false) }
        didMove(toParent: parent)
    }
    internal func navigationWillDisappear(from navigation: UINavigationController, removing: Bool, movingOut: Bool, animated: Bool) {
        navigationDuringRemoval = removing && navigation.topViewController != nil ? navigation : nil
        self.movingOut = movingOut
        forwardWillDisappear(animated)
        self.movingOut = false
        navigationDuringRemoval = nil
    }
    internal func navigationDidDisappear(removing: Bool, movingOut: Bool, animated: Bool) {
        self.movingOut = movingOut
        viewDidDisappear(animated)
        self.movingOut = false
        for child in appearanceChildren { child.forwardDidDisappear(animated) }
        if removing, parent == nil { didMove(toParent: nil) }
    }
    internal func navigationWillAppear(moving: Bool, animated: Bool) {
        if !moving { awaitingMove = false }
        pendingAttachmentAppearance = (awaitingMove, false, true)
        forwardWillAppear(animated)
    }
    internal func navigationIsAppearing(animated: Bool) { forwardIsAppearing(animated) }
    internal func navigationDidAppear(animated: Bool) { forwardDidAppear(animated) }
    internal func reorderNavigationChildren(_ controllers: [UIViewController]) {
        contained = controllers
    }
    internal func detachNavigationChild() {
        guard let container else { return }
        container.contained.removeAll { $0 === self }
        self.container = nil
    }
    open func removeFromParent() {
        guard let container else { return }
        container.contained.removeAll { $0 === self }
        self.container = nil
        didMove(toParent: nil)
    }
    open func transition(from fromViewController: UIViewController, to toViewController: UIViewController, duration: TimeInterval, options: UIView.AnimationOptions = [], animations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIViewController.transition(from:to:duration:options:animations:completion:)") }
    open var shouldAutomaticallyForwardAppearanceMethods: Bool { /* D10: automatic forwarding defaults to true. */ true }
    private var containedViewControllers: [UIViewController] {
        guard let view = viewIfLoaded else { return [] }
        return children.filter { $0.viewIfLoaded?.isDescendant(of: view) == true }
    }
    internal var appearanceChildren: [UIViewController] {
        shouldAutomaticallyForwardAppearanceMethods ? containedViewControllers : []
    }
    private var forwardingAppearanceChildren: [UIViewController] {
        appearanceChildren.filter { !$0.attachmentAppearanceRoot }
    }
    private var appearingChildren: [UIViewController] {
        forwardingAppearanceChildren.filter { $0.appearanceStarting }
    }
    internal func forwardWillAppear(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        (self as? UINavigationController)?.prepareTopView()
        appearanceStarting = true
        let resumes = suspendedForwardedAppearance != nil
        suspendedForwardedAppearance = nil
        if !resumes {
            isAppearingSent = false
            let navigationMove = parent is UINavigationController && awaitingMove
            if navigationMove { pendingAttachmentAppearance = (true, false, true) }
            let wasMoving = movingIn
            movingIn = movingIn || navigationMove
            viewWillAppear(animated)
            movingIn = wasMoving
        }
        for child in forwardingAppearanceChildren {
            guard whileCurrent() else { return }
            // A21: children inserted by viewWillAppear join the attachment
            // already started for their container.
            if let pending = pendingAttachmentAppearance, child.pendingAttachmentAppearance == nil {
                child.prepareAttachmentAppearance(moving: false, forwarded: pending.forwarded)
            }
            if child.pendingAttachmentAppearance?.forwarded != true || !child.appearanceStarting {
                child.forwardWillAppear(animated, whileCurrent: whileCurrent)
            }
        }
        if let navigation = self as? UINavigationController {
            while whileCurrent() {
                navigation.prepareTopView()
                guard let top = navigation.topViewController,
                      forwardingAppearanceChildren.contains(where: { $0 === top }),
                      !top.appearanceStarting else { break }
                top.forwardWillAppear(animated, whileCurrent: whileCurrent)
            }
        }
    }
    internal func forwardIsAppearing(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        for child in appearingChildren {
            guard whileCurrent() else { return }
            child.forwardIsAppearing(animated, whileCurrent: whileCurrent)
        }
        guard whileCurrent() else { return }
        sendIsAppearing(animated)
    }
    internal func forwardWillDisappear(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        appeared = false
        appearanceStarting = false
        attachmentAppearanceRoot = false
        pendingAttachmentAppearance = nil
        suspendedForwardedAppearance = nil
        needsLayoutAfterInterruptedChildAppearance = false
        attachmentGeneration += 1
        viewWillDisappear(animated)
        for child in appearanceChildren {
            guard whileCurrent() else { return }
            child.forwardWillDisappear(animated, whileCurrent: whileCurrent)
        }
    }
    internal func forwardDidDisappear(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        let detachment = pendingDetachmentAppearance
        let movedOut = detachment?.moving == true
        pendingDetachmentAppearance = nil
        detachmentHost = nil
        movingOut = movedOut
        viewDidDisappear(animated)
        movingOut = false
        guard whileCurrent() else { return }
        if movedOut && (parent == nil || detachment?.interrupted == true) { didMove(toParent: parent) }
        for child in appearanceChildren {
            guard whileCurrent() else { return }
            child.forwardDidDisappear(animated, whileCurrent: whileCurrent)
        }
    }
    internal func forwardLayoutAppearance(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        sendIsAppearing(animated)
        guard whileCurrent() else { return }
        forwardLayout(animated, appearing: true, whileCurrent: whileCurrent)
    }
    private func forwardLayout(_ animated: Bool, appearing: Bool, whileCurrent: () -> Bool = { true }) {
        viewWillLayoutSubviews()
        guard whileCurrent() else { return }
        viewIfLoaded?.layoutIfNeeded()
        guard whileCurrent() else { return }
        viewDidLayoutSubviews()
        guard whileCurrent() else { return }
        forwardLayoutDescendants(animated, appearing: appearing, whileCurrent: whileCurrent)
    }
    internal func forwardLayoutDescendants(_ animated: Bool, appearing: Bool, whileCurrent: () -> Bool = { true }) {
        let forwards = appearing && shouldAutomaticallyForwardAppearanceMethods
        let children = containedViewControllers
        // A23: layout visits controller views in reverse view hierarchy order,
        // while willAppear and didAppear follow the containment order.
        let layoutOrder = (viewIfLoaded?.subviews ?? []).flatMap { $0.outermostViewControllers }.reversed()
        for child in layoutOrder where children.contains(where: { $0 === child }) {
            guard whileCurrent() else { return }
            if forwards {
                guard !child.attachmentAppearanceRoot, child.appearanceStarting else { continue }
                child.forwardLayoutAppearance(animated, whileCurrent: whileCurrent)
            }
            else { child.forwardLayout(animated, appearing: false, whileCurrent: whileCurrent) }
        }
        // A20: an interruption during a child's forwarded layout invalidates
        // the container layout, which runs again before didAppear.
        if needsLayoutAfterInterruptedChildAppearance {
            needsLayoutAfterInterruptedChildAppearance = false
            guard whileCurrent() else { return }
            viewWillLayoutSubviews()
            guard whileCurrent() else { return }
            viewIfLoaded?.layoutIfNeeded()
            guard whileCurrent() else { return }
            viewDidLayoutSubviews()
        }
    }
    internal func forwardDidAppear(_ animated: Bool, whileCurrent: () -> Bool = { true }) {
        if pendingAttachmentAppearance?.forwarded == true, pendingAttachmentAppearance?.laidOut == false {
            sendIsAppearing(animated)
            guard whileCurrent() else { return }
        }
        completeAppearance(animated)
        for child in appearingChildren {
            guard whileCurrent() else { return }
            child.forwardDidAppear(animated, whileCurrent: whileCurrent)
        }
    }
    private func completeAppearance(_ animated: Bool) {
        let movedIn = pendingAttachmentAppearance?.moving == true
        pendingAttachmentAppearance = nil
        attachmentAppearanceRoot = false
        appeared = true
        hasCompletedAppearance = true
        movingIn = movedIn
        viewDidAppear(animated)
        movingIn = false
        appearanceStarting = false
        if movedIn && (!awaitingMove || parent is UINavigationController) { didMove(toParent: parent) }
    }
    internal var participatesInLayout: Bool {
        if appeared { return true }
        if let pending = pendingAttachmentAppearance, pending.laidOut && !pending.forwarded { return true }
        guard let parent, let parentView = parent.viewIfLoaded,
              viewIfLoaded?.isDescendant(of: parentView) == true else { return false }
        return parent.participatesInLayout
    }
    internal func sendIsAppearing(_ animated: Bool) {
        // A8: interrupting an appearance sends this phase only if it has not run yet.
        guard !isAppearingSent else { return }
        isAppearingSent = true
        if let pending = pendingAttachmentAppearance {
            pendingAttachmentAppearance?.laidOut = true
            movingIn = pending.moving
            viewIsAppearing(animated)
            movingIn = false
        } else {
            viewIsAppearing(animated)
        }
    }
    internal func beginAttachmentLayout() -> Bool {
        guard let pending = pendingAttachmentAppearance, !pending.laidOut, !pending.forwarded else { return false }
        sendIsAppearing(false)
        return true
    }
    private func prepareAttachmentAppearance(moving: Bool, forwarded: Bool) {
        let resumed = suspendedForwardedAppearance != nil
        pendingAttachmentAppearance = (moving || suspendedForwardedAppearance == true, resumed && isAppearingSent, forwarded)
        for child in forwardingAppearanceChildren { child.prepareAttachmentAppearance(moving: false, forwarded: forwarded) }
    }
    private func finishDetachmentAppearance() {
        guard pendingDetachmentAppearance != nil else { return }
        forwardDidDisappear(false)
    }
    internal func scheduleContainerLayout() {
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated { self?.viewIfLoaded?.layoutIfNeeded() }
        }
    }
    internal func childViewWillAttach(to destination: UIView) {
        guard let parent = parent ?? destination.enclosingController,
              parent.appeared || parent.appearanceStarting,
              let parentView = parent.viewIfLoaded, destination.isDescendant(of: parentView) else { return }
        if (parent as? UINavigationController)?.managingTopAppearance == true { return }
        // A10: disabling automatic appearance forwarding leaves layout work intact.
        guard parent.shouldAutomaticallyForwardAppearanceMethods else {
            if parent.appeared { parent.scheduleContainerLayout() }
            return
        }
        guard !presenting, !appeared, !appearanceStarting else { return }
        // A19/A23: reattachment to the same container supersedes a pending disappearance.
        let continuingMove = pendingDetachmentAppearance?.interrupted == true && pendingDetachmentAppearance?.movingIn == true
        if pendingDetachmentAppearance?.interrupted == true || detachmentHost === parent {
            pendingDetachmentAppearance = nil
            detachmentHost = nil
        } else {
            finishDetachmentAppearance()
        }
        attachmentGeneration += 1
        let generation = attachmentGeneration
        let moving = awaitingMove || continuingMove || suspendedForwardedAppearance == true
        // A18: while the container's first appearance is running, it owns the
        // remaining phases of the newly attached child. An otherwise visible
        // container schedules a distinct attachment appearance (A2).
        let forwarded = parent.appearanceStarting && parent.pendingAttachmentAppearance?.forwarded != false
        attachmentAppearanceRoot = !forwarded
        prepareAttachmentAppearance(moving: moving, forwarded: forwarded)
        movingIn = moving
        forwardWillAppear(false)
        movingIn = false
        guard !forwarded || parent.appeared else { return }
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.attachmentGeneration == generation, self.viewIfLoaded?.window != nil,
                      self.viewIfLoaded?.isDescendant(of: parentView) == true else { return }
                parentView.layoutIfNeeded()
                guard !forwarded, self.attachmentGeneration == generation, self.pendingAttachmentAppearance != nil else { return }
                self.forwardDidAppear(false)
            }
        }
    }
    internal func childViewDidAttach() {
        // A22/A23: reinserting a previously appeared child delivers its
        // appearing phase as soon as it is in the window.
        guard hasCompletedAppearance, pendingAttachmentAppearance?.forwarded == false,
              viewIfLoaded?.window != nil else { return }
        sendIsAppearing(false)
    }
    private func suspendForwardedAppearance() {
        appearanceStarting = false
        suspendedForwardedAppearance = pendingAttachmentAppearance?.moving ?? false
        attachmentAppearanceRoot = false
        pendingAttachmentAppearance = nil
        attachmentGeneration += 1
        for child in appearingChildren { child.suspendForwardedAppearance() }
    }
    internal func childViewWillDetach(throughAncestor: Bool = false) {
        guard let host = viewIfLoaded?.superview?.enclosingController else { return }
        if (host as? UINavigationController)?.managingTopAppearance == true { return }
        if appearance?.appearing == false {
            host.scheduleContainerLayout()
            return
        }
        guard (parent ?? host).shouldAutomaticallyForwardAppearanceMethods else {
            if host.appeared { host.scheduleContainerLayout() }
            return
        }
        guard !dismissing, appeared || appearanceStarting else { return }
        let interrupted = !appeared
        if interrupted {
            // A19–A20: a child in its container's forwarded appearance
            // resumes at the phase already reached on its next attachment.
            if pendingAttachmentAppearance?.forwarded != false {
                if isAppearingSent { host.needsLayoutAfterInterruptedChildAppearance = true }
                suspendForwardedAppearance()
                return
            }
            let generation = attachmentGeneration
            forwardIsAppearing(false)
            guard attachmentGeneration == generation, appearanceStarting else { return }
        }
        let moving = parent != nil && !throughAncestor && (awaitingRemoval || pendingAttachmentAppearance?.moving == true)
        pendingDetachmentAppearance = (moving, interrupted, pendingAttachmentAppearance?.moving == true)
        detachmentHost = host
        movingOut = moving
        let generation = attachmentGeneration + 1
        forwardWillDisappear(false)
        movingOut = false
        RunLoop.main.perform { [self, weak host] in
            MainActor.assumeIsolated {
                guard self.attachmentGeneration == generation, self.pendingDetachmentAppearance != nil else { return }
                host?.viewIfLoaded?.layoutIfNeeded()
                guard self.attachmentGeneration == generation else { return }
                self.finishDetachmentAppearance()
            }
        }
    }
    open func beginAppearanceTransition(_ isAppearing: Bool, animated: Bool) {
        if appearance?.appearing == isAppearing {
            appearanceDepth += 1
            return
        }
        if let previous = appearance, previous.appearing {
            forwardIsAppearing(previous.animated)
        }
        appearance = (isAppearing, animated)
        appearanceDepth = 1
        loadViewIfNeeded()
        if isAppearing { forwardWillAppear(animated) }
        else { forwardWillDisappear(animated) }
    }
    open func endAppearanceTransition() {
        guard let transition = appearance else { return }
        appearanceDepth -= 1
        guard appearanceDepth == 0 else { return }
        appearance = nil
        if transition.appearing {
            finishManualAppearance(transition.animated)
        } else {
            forwardDidDisappear(transition.animated)
        }
    }
    private func finishManualAppearance(_ animated: Bool) {
        sendIsAppearing(animated)
        completeAppearance(animated)
        for child in appearingChildren { child.finishManualAppearance(animated) }
    }
    open class var hierarchyInconsistencyException: NSExceptionName { NSExceptionName(rawValue: "UIViewControllerHierarchyInconsistency") }
    open func willMove(toParent parent: UIViewController?) { awaitingRemoval = parent == nil }
    open func didMove(toParent parent: UIViewController?) {
        awaitingMove = false
        awaitingRemoval = false
    }
    open var presentingViewController: UIViewController? { presenter ?? container?.presentingViewController }
    open var presentedViewController: UIViewController? { presented ?? container?.presentedViewController }
    open var parent: UIViewController? { container }
    open var navigationController: UINavigationController? { navigationDuringRemoval ?? (parent as? UINavigationController) ?? parent?.navigationController }
    open var navigationItem: UINavigationItem {
        if let storedNavigationItem { return storedNavigationItem }
        let item = UINavigationItem(title: title ?? "")
        item.title = title
        storedNavigationItem = item
        return item
    }
    open func setContentScrollView(_ scrollView: UIScrollView?) { nashiUnimplemented("UIViewController.setContentScrollView(_:)") }
    open var hidesBottomBarWhenPushed: Bool {
        get { nashiUnimplemented("UIViewController.hidesBottomBarWhenPushed") }
        set { nashiUnimplemented("UIViewController.hidesBottomBarWhenPushed") }
    }
    open func setNeedsUpdateContentUnavailableConfiguration() { nashiUnimplemented("UIViewController.setNeedsUpdateContentUnavailableConfiguration()") }
    open var extensionContext: NSExtensionContext? { nashiUnimplemented("UIViewController.extensionContext") }
    open var childForScreenEdgesDeferringSystemGestures: UIViewController? { nashiUnimplemented("UIViewController.childForScreenEdgesDeferringSystemGestures") }
    open func setNeedsUpdateOfScreenEdgesDeferringSystemGestures() { nashiUnimplemented("UIViewController.setNeedsUpdateOfScreenEdgesDeferringSystemGestures()") }
    open var prefersHomeIndicatorAutoHidden: Bool { /* https://developer.apple.com/documentation/uikit/uiviewcontroller/prefershomeindicatorautohidden */ false }
    open var childForHomeIndicatorAutoHidden: UIViewController? { /* https://developer.apple.com/documentation/uikit/uiviewcontroller/childforhomeindicatorautohidden */ nil }
    open func setNeedsUpdateOfHomeIndicatorAutoHidden() { /* https://developer.apple.com/documentation/uikit/uiviewcontroller/setneedsupdateofhomeindicatorautohidden(): it is read when drawn. */ }
    open var focusGroupIdentifier: String? {
        get { nashiUnimplemented("UIViewController.focusGroupIdentifier") }
        set { nashiUnimplemented("UIViewController.focusGroupIdentifier") }
    }
    open var prefersPointerLocked: Bool { nashiUnimplemented("UIViewController.prefersPointerLocked") }
    open func setNeedsUpdateOfPrefersPointerLocked() { nashiUnimplemented("UIViewController.setNeedsUpdateOfPrefersPointerLocked()") }
    open var childViewControllerForPointerLock: UIViewController? { nashiUnimplemented("UIViewController.childViewControllerForPointerLock") }
    open var prefersStatusBarHidden: Bool { traitCollection.verticalSizeClass == .compact }
    open var childForStatusBarHidden: UIViewController? { /* https://developer.apple.com/documentation/uikit/uiviewcontroller/childforstatusbarhidden */ nil }
    open var childForStatusBarStyle: UIViewController? { nashiUnimplemented("UIViewController.childForStatusBarStyle") }
    open var modalPresentationCapturesStatusBarAppearance: Bool {
        get { nashiUnimplemented("UIViewController.modalPresentationCapturesStatusBarAppearance") }
        set { nashiUnimplemented("UIViewController.modalPresentationCapturesStatusBarAppearance") }
    }
    open func setNeedsStatusBarAppearanceUpdate() { /* https://developer.apple.com/documentation/uikit/uiviewcontroller/setneedsstatusbarappearanceupdate(): it is read when asked. */ }
    open var performsActionsWhilePresentingModally: Bool { nashiUnimplemented("UIViewController.performsActionsWhilePresentingModally") }
    open var isEditing: Bool {
        get { nashiUnimplemented("UIViewController.isEditing") }
        set { nashiUnimplemented("UIViewController.isEditing") }
    }
    open func setEditing(_ editing: Bool, animated: Bool) { nashiUnimplemented("UIViewController.setEditing(_:animated:)") }
    open func didReceiveMemoryWarning() { nashiUnimplemented("UIViewController.didReceiveMemoryWarning()") }
    open var restorationIdentifier: String? {
        get { nashiUnimplemented("UIViewController.restorationIdentifier") }
        set { nashiUnimplemented("UIViewController.restorationIdentifier") }
    }
    open func encodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIViewController.encodeRestorableState(with:)") }
    open func decodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIViewController.decodeRestorableState(with:)") }
    open func applicationFinishedRestoringState() { nashiUnimplemented("UIViewController.applicationFinishedRestoringState()") }
    open var interactionActivityTrackingBaseName: String? {
        get { nashiUnimplemented("UIViewController.interactionActivityTrackingBaseName") }
        set { nashiUnimplemented("UIViewController.interactionActivityTrackingBaseName") }
    }
}

// Nashi-owned Swift ABI entry point for the hosted sheet in SwiftUI.
@_silgen_name("_NashiConfigureHostedSheet")
@usableFromInline
@MainActor
internal func nashiConfigureHostedSheet(_ controller: UIViewController) {
    controller.usesHostingSheetContainer = true
}
