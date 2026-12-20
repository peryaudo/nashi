// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class AttachmentCopperHarborLantern: UIView {
    var onAttach: (() -> Void)?

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard superview != nil, let action = onAttach else { return }
        onAttach = nil
        action()
    }
}

private final class ControllerCopperHarborLantern: UIViewController {
    let content: UIView
    private(set) var appeared = false

    init(content: UIView) {
        self.content = content
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func loadView() {
        view = content
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        appeared = true
    }
}

@MainActor
func probe_UIKit_AppLaunch_copper_harbor_lantern(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 5, y: 9, width: 173, height: 103))
    let originalContent = AttachmentCopperHarborLantern(frame: .zero)
    let replacementContent = UIView(frame: .zero)
    let original = ControllerCopperHarborLantern(content: originalContent)
    let replacement = ControllerCopperHarborLantern(content: replacementContent)
    defer {
        originalContent.onAttach = nil
        window.isHidden = true
        window.rootViewController = nil
    }
    originalContent.onAttach = {
        window.rootViewController = replacement
    }
    window.rootViewController = original
    window.makeKeyAndVisible()
    ProbeRunLoop.run(until: { original.appeared && replacement.appeared }, timeout: 0.5)
    r.record("appeared", [original.appeared, replacement.appeared])
    r.record("replacementIsRoot", window.rootViewController === replacement)
    r.record("attached", [originalContent.window === window, replacementContent.window === window])
    r.record("parented", [originalContent.superview != nil, replacementContent.superview != nil])
}
