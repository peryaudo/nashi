// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TouchActionTarget: NSObject {
    var expectedSender: NSObject?
    var expectedEvent: UIEvent?
    var calls: [String] = []
    @objc func zero() { calls.append("zero") }
    @objc func one(_ sender: NSObject) { calls.append(sender === expectedSender ? "one" : "wrongSender") }
    @objc func two(_ sender: NSObject, event: UIEvent) {
        calls.append(sender === expectedSender && event === expectedEvent ? "two" : "wrongArguments")
    }
}

@MainActor
func probe_UIKit_TouchEvents_application_send_action(_ r: Recorder) {
    let app = UIApplication.shared
    let target = TouchActionTarget()
    let sender = NSObject()
    let event = UIEvent()
    target.expectedSender = sender
    target.expectedEvent = event
    r.record("zero", app.sendAction(#selector(TouchActionTarget.zero), to: target, from: sender, for: event))
    r.record("one", app.sendAction(#selector(TouchActionTarget.one(_:)), to: target, from: sender, for: event))
    r.record("two", app.sendAction(#selector(TouchActionTarget.two(_:event:)), to: target, from: sender, for: event))
    r.record("calls", target.calls)
}
