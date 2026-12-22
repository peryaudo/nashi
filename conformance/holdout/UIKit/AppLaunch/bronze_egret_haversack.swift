// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class WindowBronzeEgretHaversack: UIWindow {
    var observe: ((String) -> Void)?

    override func becomeKey() {
        observe?("become.enter")
        super.becomeKey()
        observe?("become.exit")
    }

    override func resignKey() {
        observe?("resign.enter")
        super.resignKey()
        observe?("resign.exit")
    }
}

@MainActor
func probe_UIKit_AppLaunch_bronze_egret_haversack(_ r: Recorder) {
    let first = WindowBronzeEgretHaversack(frame: CGRect(x: 27, y: 35, width: 115, height: 169))
    let second = WindowBronzeEgretHaversack(frame: CGRect(x: 9, y: 19, width: 151, height: 193))
    var events: [String] = []
    var keys: [[Bool]] = []
    func log(_ event: String) {
        events.append(event)
        keys.append([first.isKeyWindow, second.isKeyWindow])
    }
    first.observe = { log("first." + $0) }
    second.observe = { log("second." + $0) }
    defer {
        first.observe = nil
        second.observe = nil
        first.isHidden = true
        second.isHidden = true
    }

    func step(_ name: String, _ action: () -> Void) {
        events.removeAll()
        keys.removeAll()
        action()
        r.record(name + "ReturnedKey", [first.isKeyWindow, second.isKeyWindow])
        r.record(name + "ReturnedHidden", [first.isHidden, second.isHidden])
        r.record(name + "ReturnedEvents", events)
        r.record(name + "ReturnedEventKeys", keys)
        ProbeRunLoop.run(for: 0.1)
        r.record(name + "SettledKey", [first.isKeyWindow, second.isKeyWindow])
        r.record(name + "SettledEvents", events)
        r.record(name + "SettledEventKeys", keys)
    }

    step("showFirst") { first.makeKeyAndVisible() }
    step("hideFirst") { first.isHidden = true }
    step("showSecond") { second.makeKeyAndVisible() }
    step("hideSecond") { second.isHidden = true }
    step("showFirstAgain") { first.isHidden = false }
}
