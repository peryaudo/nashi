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
}
