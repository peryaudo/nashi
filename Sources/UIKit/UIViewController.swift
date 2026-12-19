// SPDX-License-Identifier: Apache-2.0

// The view controller as far as the launch of an app needs it (docs/spec/UIKit/AppLaunch.md).
import Foundation
internal import NashiRuntime

@MainActor
@objc(UIViewController)
open class UIViewController: UIResponder, @preconcurrency NSCoding {
    public init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        nashiUnimplemented("UIViewController.init(nibName:bundle:)")
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIViewController.init(coder:)") }
    public convenience override init() { nashiUnimplemented("UIViewController.init()") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIViewController.encode(with:)") }

    open var view: UIView! {
        get { nashiUnimplemented("UIViewController.view") }
        set { nashiUnimplemented("UIViewController.view") }
    }
    open var viewIfLoaded: UIView? { nashiUnimplemented("UIViewController.viewIfLoaded") }
    open var isViewLoaded: Bool { nashiUnimplemented("UIViewController.isViewLoaded") }
    open func loadView() { nashiUnimplemented("UIViewController.loadView()") }
    open func loadViewIfNeeded() { nashiUnimplemented("UIViewController.loadViewIfNeeded()") }
    open func viewDidLoad() { nashiUnimplemented("UIViewController.viewDidLoad()") }
    open func viewWillAppear(_ animated: Bool) { nashiUnimplemented("UIViewController.viewWillAppear(_:)") }
    open func viewIsAppearing(_ animated: Bool) { nashiUnimplemented("UIViewController.viewIsAppearing(_:)") }
    open func viewDidAppear(_ animated: Bool) { nashiUnimplemented("UIViewController.viewDidAppear(_:)") }
    open func viewWillLayoutSubviews() { nashiUnimplemented("UIViewController.viewWillLayoutSubviews()") }
    open func viewDidLayoutSubviews() { nashiUnimplemented("UIViewController.viewDidLayoutSubviews()") }
}
