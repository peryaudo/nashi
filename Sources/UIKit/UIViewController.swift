// SPDX-License-Identifier: Apache-2.0

// The view controller as far as the launch of an app needs it (docs/spec/UIKit/AppLaunch.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIViewController)
open class UIViewController: UIResponder, @preconcurrency NSCoding {
    private let nibName: String?
    private var loadedView: UIView?

    public init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        nibName = nibNameOrNil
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
    open var nibName: String? { nashiUnimplemented("UIViewController.nibName") }
    open var nibBundle: Bundle? { nashiUnimplemented("UIViewController.nibBundle") }
    open var title: String? {
        get { nashiUnimplemented("UIViewController.title") }
        set { nashiUnimplemented("UIViewController.title") }
    }
    open var preferredContentSize: CGSize {
        get { nashiUnimplemented("UIViewController.preferredContentSize") }
        set { nashiUnimplemented("UIViewController.preferredContentSize") }
    }
    open func viewWillDisappear(_ animated: Bool) { nashiUnimplemented("UIViewController.viewWillDisappear(_:)") }
    open func viewDidDisappear(_ animated: Bool) { nashiUnimplemented("UIViewController.viewDidDisappear(_:)") }
    open var isBeingDismissed: Bool { nashiUnimplemented("UIViewController.isBeingDismissed") }
    open var isBeingPresented: Bool { nashiUnimplemented("UIViewController.isBeingPresented") }
    open var isMovingFromParent: Bool { nashiUnimplemented("UIViewController.isMovingFromParent") }
    open var isMovingToParent: Bool { nashiUnimplemented("UIViewController.isMovingToParent") }
    open func updateProperties() { nashiUnimplemented("UIViewController.updateProperties()") }
    open func updatePropertiesIfNeeded() { nashiUnimplemented("UIViewController.updatePropertiesIfNeeded()") }
    open func setNeedsUpdateProperties() { nashiUnimplemented("UIViewController.setNeedsUpdateProperties()") }
    open var additionalSafeAreaInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIViewController.additionalSafeAreaInsets") }
        set { nashiUnimplemented("UIViewController.additionalSafeAreaInsets") }
    }
    open func viewSafeAreaInsetsDidChange() { nashiUnimplemented("UIViewController.viewSafeAreaInsetsDidChange()") }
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
    open func setNeedsUpdateOfSupportedInterfaceOrientations() { nashiUnimplemented("UIViewController.setNeedsUpdateOfSupportedInterfaceOrientations()") }
    open var prefersInterfaceOrientationLocked: Bool { nashiUnimplemented("UIViewController.prefersInterfaceOrientationLocked") }
    open func setNeedsUpdateOfPrefersInterfaceOrientationLocked() { nashiUnimplemented("UIViewController.setNeedsUpdateOfPrefersInterfaceOrientationLocked()") }
    open var childForInterfaceOrientationLock: UIViewController? { nashiUnimplemented("UIViewController.childForInterfaceOrientationLock") }
    open func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool { nashiUnimplemented("UIViewController.shouldPerformSegue(withIdentifier:sender:)") }
    open func performSegue(withIdentifier identifier: String, sender: Any?) { nashiUnimplemented("UIViewController.performSegue(withIdentifier:sender:)") }
    open func canPerformUnwindSegueAction(_ action: Selector, from fromViewController: UIViewController, sender: Any?) -> Bool { nashiUnimplemented("UIViewController.canPerformUnwindSegueAction(_:from:sender:)") }
    open func show(_ vc: UIViewController, sender: Any?) { nashiUnimplemented("UIViewController.show(_:sender:)") }
    open func showDetailViewController(_ vc: UIViewController, sender: Any?) { nashiUnimplemented("UIViewController.showDetailViewController(_:sender:)") }
    open func present(_ viewControllerToPresent: UIViewController, animated flag: Bool, completion: (() -> Void)? = nil) { nashiUnimplemented("UIViewController.present(_:animated:completion:)") }
    open func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) { nashiUnimplemented("UIViewController.dismiss(animated:completion:)") }
    open var modalPresentationStyle: UIModalPresentationStyle {
        get { nashiUnimplemented("UIViewController.modalPresentationStyle") }
        set { nashiUnimplemented("UIViewController.modalPresentationStyle") }
    }
    open var isModalInPresentation: Bool {
        get { nashiUnimplemented("UIViewController.isModalInPresentation") }
        set { nashiUnimplemented("UIViewController.isModalInPresentation") }
    }
    open var definesPresentationContext: Bool {
        get { nashiUnimplemented("UIViewController.definesPresentationContext") }
        set { nashiUnimplemented("UIViewController.definesPresentationContext") }
    }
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
    open var children: [UIViewController] { nashiUnimplemented("UIViewController.children") }
    open func addChild(_ childController: UIViewController) { nashiUnimplemented("UIViewController.addChild(_:)") }
    open func removeFromParent() { nashiUnimplemented("UIViewController.removeFromParent()") }
    open func transition(from fromViewController: UIViewController, to toViewController: UIViewController, duration: TimeInterval, options: UIView.AnimationOptions = [], animations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIViewController.transition(from:to:duration:options:animations:completion:)") }
    open var shouldAutomaticallyForwardAppearanceMethods: Bool { nashiUnimplemented("UIViewController.shouldAutomaticallyForwardAppearanceMethods") }
    open func beginAppearanceTransition(_ isAppearing: Bool, animated: Bool) { nashiUnimplemented("UIViewController.beginAppearanceTransition(_:animated:)") }
    open func endAppearanceTransition() { nashiUnimplemented("UIViewController.endAppearanceTransition()") }
    open class var hierarchyInconsistencyException: NSExceptionName { nashiUnimplemented("UIViewController.hierarchyInconsistencyException") }
    open func willMove(toParent parent: UIViewController?) { nashiUnimplemented("UIViewController.willMove(toParent:)") }
    open func didMove(toParent parent: UIViewController?) { nashiUnimplemented("UIViewController.didMove(toParent:)") }
    open var presentingViewController: UIViewController? { nashiUnimplemented("UIViewController.presentingViewController") }
    open var presentedViewController: UIViewController? { nashiUnimplemented("UIViewController.presentedViewController") }
    open var parent: UIViewController? { nashiUnimplemented("UIViewController.parent") }
    open var hidesBottomBarWhenPushed: Bool {
        get { nashiUnimplemented("UIViewController.hidesBottomBarWhenPushed") }
        set { nashiUnimplemented("UIViewController.hidesBottomBarWhenPushed") }
    }
    open func setNeedsUpdateContentUnavailableConfiguration() { nashiUnimplemented("UIViewController.setNeedsUpdateContentUnavailableConfiguration()") }
    open var extensionContext: NSExtensionContext? { nashiUnimplemented("UIViewController.extensionContext") }
    open var childForScreenEdgesDeferringSystemGestures: UIViewController? { nashiUnimplemented("UIViewController.childForScreenEdgesDeferringSystemGestures") }
    open func setNeedsUpdateOfScreenEdgesDeferringSystemGestures() { nashiUnimplemented("UIViewController.setNeedsUpdateOfScreenEdgesDeferringSystemGestures()") }
    open var prefersHomeIndicatorAutoHidden: Bool { nashiUnimplemented("UIViewController.prefersHomeIndicatorAutoHidden") }
    open var childForHomeIndicatorAutoHidden: UIViewController? { nashiUnimplemented("UIViewController.childForHomeIndicatorAutoHidden") }
    open func setNeedsUpdateOfHomeIndicatorAutoHidden() { nashiUnimplemented("UIViewController.setNeedsUpdateOfHomeIndicatorAutoHidden()") }
    open var focusGroupIdentifier: String? {
        get { nashiUnimplemented("UIViewController.focusGroupIdentifier") }
        set { nashiUnimplemented("UIViewController.focusGroupIdentifier") }
    }
    open var prefersPointerLocked: Bool { nashiUnimplemented("UIViewController.prefersPointerLocked") }
    open func setNeedsUpdateOfPrefersPointerLocked() { nashiUnimplemented("UIViewController.setNeedsUpdateOfPrefersPointerLocked()") }
    open var childViewControllerForPointerLock: UIViewController? { nashiUnimplemented("UIViewController.childViewControllerForPointerLock") }
    open var prefersStatusBarHidden: Bool { nashiUnimplemented("UIViewController.prefersStatusBarHidden") }
    open var childForStatusBarHidden: UIViewController? { nashiUnimplemented("UIViewController.childForStatusBarHidden") }
    open var childForStatusBarStyle: UIViewController? { nashiUnimplemented("UIViewController.childForStatusBarStyle") }
    open var modalPresentationCapturesStatusBarAppearance: Bool {
        get { nashiUnimplemented("UIViewController.modalPresentationCapturesStatusBarAppearance") }
        set { nashiUnimplemented("UIViewController.modalPresentationCapturesStatusBarAppearance") }
    }
    open func setNeedsStatusBarAppearanceUpdate() { nashiUnimplemented("UIViewController.setNeedsStatusBarAppearanceUpdate()") }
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
