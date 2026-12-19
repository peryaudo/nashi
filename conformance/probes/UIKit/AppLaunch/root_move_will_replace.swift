// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class MovementRootMoveWillReplace: UIView {
    var onAttach: (() -> Void)?
    var observe: ((String) -> Void)?

    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        observe?(newSuperview == nil ? "willDetach" : "willAttach")
        guard newSuperview != nil, let action = onAttach else { return }
        onAttach = nil
        action()
    }
}

private final class RootRootMoveWillReplace: UIViewController {
    let content: UIView
    var observe: ((String) -> Void)?

    init(content: UIView) {
        self.content = content
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func loadView() {
        observe?("loadView")
        view = content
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
func probe_UIKit_AppLaunch_root_move_will_replace(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 5, y: 9, width: 127, height: 183))
    let originalContent = MovementRootMoveWillReplace(frame: .zero)
    let replacementContent = UIView(frame: .zero)
    let original = RootRootMoveWillReplace(content: originalContent)
    let replacement = RootRootMoveWillReplace(content: replacementContent)
    var events: [String] = []
    original.observe = { events.append("original." + $0) }
    replacement.observe = { events.append("replacement." + $0) }
    originalContent.observe = { events.append("movement." + $0) }
    defer {
        originalContent.onAttach = nil
        originalContent.observe = nil
        original.observe = nil
        replacement.observe = nil
        window.isHidden = true
        window.rootViewController = nil
    }
    func observe(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Root", [window.rootViewController === original,
                                  window.rootViewController === replacement,
                                  window.rootViewController == nil])
        r.record(phase + "Window", [window.isHidden, window.isKeyWindow])
        r.record(phase + "Loaded", [original.isViewLoaded, replacement.isViewLoaded])
        r.record(phase + "Attached", [originalContent.window === window, replacementContent.window === window])
        r.record(phase + "Parented", [originalContent.superview != nil, replacementContent.superview != nil])
    }
    originalContent.onAttach = {
        events.append("mutation.begin")
        window.rootViewController = replacement
        events.append("mutation.end")
    }
    window.rootViewController = original
    window.makeKeyAndVisible()
    observe("returned")
    ProbeRunLoop.run(for: 0.12)
    observe("settled")
    r.snapshot("finalHierarchy", window, size: window.bounds.size)
}
