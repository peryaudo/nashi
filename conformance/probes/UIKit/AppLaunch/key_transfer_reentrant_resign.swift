// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ReentrantKeyWindow: UIWindow {
    var observe: ((String) -> Void)?
    var onResign: (() -> Void)?

    override func becomeKey() {
        observe?("become.enter")
        super.becomeKey()
        observe?("become.exit")
    }
    override func resignKey() {
        observe?("resign.enter")
        super.resignKey()
        if let action = onResign {
            onResign = nil
            action()
        }
        observe?("resign.exit")
    }
}

@MainActor
func probe_UIKit_AppLaunch_key_transfer_reentrant_resign(_ r: Recorder) {
    let first = ReentrantKeyWindow(frame: CGRect(x: 1, y: 2, width: 100, height: 110))
    let second = ReentrantKeyWindow(frame: CGRect(x: 5, y: 7, width: 120, height: 90))
    let third = ReentrantKeyWindow(frame: CGRect(x: 9, y: 13, width: 140, height: 80))
    let windows = [first, second, third]
    var events: [String] = []
    var states: [[Bool]] = []
    func keyStates() -> [Bool] { windows.map { $0.isKeyWindow } }
    func observe(_ event: String) {
        events.append(event)
        states.append(keyStates())
    }
    first.observe = { observe("first." + $0) }
    second.observe = { observe("second." + $0) }
    third.observe = { observe("third." + $0) }
    defer {
        for window in windows {
            window.observe = nil
            window.onResign = nil
        }
        for window in windows { window.isHidden = true }
    }
    first.makeKeyAndVisible()
    second.isHidden = false
    third.isHidden = false
    r.record("beforeTransfer", keyStates())
    events.removeAll()
    states.removeAll()
    first.onResign = {
        observe("nested.enter")
        third.makeKey()
        observe("nested.exit")
    }
    second.makeKey()
    r.record("afterTransferEvents", events)
    r.record("afterTransferStates", states)
    r.record("afterTransferKeys", keyStates())
    ProbeRunLoop.turn(2)
    r.record("settledEvents", events)
    r.record("settledStates", states)
    r.record("settledKeys", keyStates())
}
