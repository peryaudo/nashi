// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentSaffronDunlinClothespin: UIView {
    var observe: ((String) -> Void)?

    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        observe?(newSuperview == nil ? "willDetach" : "willAttach")
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        observe?(superview == nil ? "didDetach" : "didAttach")
    }
}

private final class ControllerSaffronDunlinClothespin: UIViewController {
    let content = ContentSaffronDunlinClothespin(frame: .zero)
    var observe: ((String) -> Void)?

    override func loadView() {
        view = content
        observe?("loadView")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        observe?("didLoad")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        observe?("willAppear")
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        observe?("isAppearing")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        observe?("didAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        observe?("willDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        observe?("didDisappear")
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        observe?("willLayout")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        observe?("didLayout")
    }
}

@MainActor
func probe_UIKit_AppLaunch_saffron_dunlin_clothespin(_ r: Recorder) {
    // `earlier` is created before `later` and shown after it.
    let earlier = UIWindow(frame: CGRect(x: 39, y: 45, width: 99, height: 151))
    let later = UIWindow(frame: CGRect(x: 19, y: 47, width: 139, height: 187))
    let earlierRoot = ControllerSaffronDunlinClothespin()
    let laterRoot = ControllerSaffronDunlinClothespin()
    let controllers = [earlierRoot, laterRoot]
    var events: [String] = []
    earlierRoot.observe = { events.append("earlier." + $0) }
    laterRoot.observe = { events.append("later." + $0) }
    defer {
        for controller in controllers { controller.observe = nil }
        earlier.isHidden = true
        later.isHidden = true
        earlier.rootViewController = nil
        later.rootViewController = nil
    }

    earlier.rootViewController = earlierRoot
    later.rootViewController = laterRoot
    later.makeKeyAndVisible()
    earlier.isHidden = false
    r.record("returnedEvents", events)
    r.record("returnedKey", [earlier.isKeyWindow, later.isKeyWindow])
    ProbeRunLoop.run(for: 0.15)
    r.record("settledEvents", events)
    r.record("settledKey", [earlier.isKeyWindow, later.isKeyWindow])
}
