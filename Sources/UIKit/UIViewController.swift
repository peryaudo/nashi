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
        set { loadedView = newValue }
    }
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
    // Default callbacks (memo D25, D28–D30).
    open func viewDidLoad() {}
    open func viewWillAppear(_ animated: Bool) {}
    open func viewIsAppearing(_ animated: Bool) {}
    open func viewDidAppear(_ animated: Bool) {}
    open func viewWillLayoutSubviews() {}
    open func viewDidLayoutSubviews() {}
}
