// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

private final class TouchChainView: UIView {
    var log: ((String) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("view")
        super.touchesBegan(touches, with: event)
    }
}

private final class TouchChainController: UIViewController {
    var log: ((String) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("controller")
        super.touchesBegan(touches, with: event)
    }
}

private final class TouchChainWindow: UIWindow {
    var log: ((String) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("window")
    }
}

@MainActor
func probe_UIKit_TouchEvents_responder_forwarding_chain(_ r: Recorder) {
    let window = TouchChainWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let controller = TouchChainController()
    let root = TouchChainView()
    let child = UIView()
    var calls: [String] = []
    root.log = { entry in calls.append(entry) }
    controller.log = root.log
    window.log = root.log
    controller.view = root
    root.addSubview(child)
    window.rootViewController = controller
    window.isHidden = false
    defer { window.isHidden = true }
    child.touchesBegan([], with: nil)
    r.record("calls", calls)
}
