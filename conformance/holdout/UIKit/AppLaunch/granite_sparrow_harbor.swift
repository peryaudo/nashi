// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class GraniteSparrowHarborWindow: UIWindow {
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
func probe_UIKit_AppLaunch_granite_sparrow_harbor(_ r: Recorder) {
    let first = GraniteSparrowHarborWindow(frame: CGRect(x: 1, y: 2, width: 91, height: 137))
    let second = GraniteSparrowHarborWindow(frame: CGRect(x: 5, y: 7, width: 85, height: 101))
    let third = GraniteSparrowHarborWindow(frame: CGRect(x: 9, y: 13, width: 160, height: 95))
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
