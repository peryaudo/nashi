// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

private final class NonemptyChainView: UIView {
    var log: ((String, Set<UITouch>, UIEvent?) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("view", touches, event)
        super.touchesBegan(touches, with: event)
    }
}

private final class NonemptyChainController: UIViewController {
    var log: ((String, Set<UITouch>, UIEvent?) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("controller", touches, event)
        super.touchesBegan(touches, with: event)
    }
}

private final class NonemptyChainWindow: UIWindow {
    var log: ((String, Set<UITouch>, UIEvent?) -> Void)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log?("window", touches, event)
    }
}

@MainActor
func probe_UIKit_TouchEvents_responder_forwarding_chain_touch(_ r: Recorder) {
    let window = NonemptyChainWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let controller = NonemptyChainController()
    let root = NonemptyChainView()
    let child = UIView()
    let touch = UITouch()
    let event = UIEvent()
    var expectedEvent: UIEvent?
    var calls: [String] = []
    var counts: [Int] = []
    var touchMatches: [Bool] = []
    var eventMatches: [Bool] = []
    root.log = { name, touches, receivedEvent in
        calls.append(name)
        counts.append(touches.count)
        touchMatches.append(touches.first === touch)
        eventMatches.append(receivedEvent === expectedEvent)
    }
    controller.log = root.log
    window.log = root.log
    controller.view = root
    root.addSubview(child)
    window.rootViewController = controller
    window.isHidden = false
    defer { window.isHidden = true }

    child.touchesBegan([touch], with: nil)
    r.record("nilEventCalls", calls)
    r.record("nilEventCounts", counts)
    r.record("nilEventTouchMatches", touchMatches)
    r.record("nilEventMatches", eventMatches)

    calls.removeAll()
    counts.removeAll()
    touchMatches.removeAll()
    eventMatches.removeAll()
    expectedEvent = event
    child.touchesBegan([touch], with: event)
    r.record("eventCalls", calls)
    r.record("eventCounts", counts)
    r.record("eventTouchMatches", touchMatches)
    r.record("eventMatches", eventMatches)
}
