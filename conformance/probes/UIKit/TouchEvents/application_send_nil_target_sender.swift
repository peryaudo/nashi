// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class NilSenderActionView: UIView {
    var calls = 0
    @objc func nashiTouchSenderAction() { calls += 1 }
}

@MainActor
func probe_UIKit_TouchEvents_application_send_nil_target_sender(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let controller = UIViewController()
    let parent = NilSenderActionView(frame: window.bounds)
    let plainSender = UIView(frame: CGRect(x: 10, y: 10, width: 40, height: 40))
    let handlingSender = NilSenderActionView(frame: CGRect(x: 60, y: 10, width: 40, height: 40))
    controller.view = parent
    parent.addSubview(plainSender)
    parent.addSubview(handlingSender)
    window.rootViewController = controller
    window.isHidden = false
    defer { window.isHidden = true }

    let app = UIApplication.shared
    let action = #selector(NilSenderActionView.nashiTouchSenderAction)
    r.record("plainSenderNextIsParent", plainSender.next === parent)
    r.record("handlingSenderNextIsParent", handlingSender.next === parent)
    r.record("plainSenderHandled", app.sendAction(action, to: nil, from: plainSender, for: nil))
    r.record("plainSenderParentCalls", parent.calls)
    r.record("plainSenderOtherCalls", handlingSender.calls)

    parent.calls = 0
    handlingSender.calls = 0
    r.record("handlingSenderHandled", app.sendAction(action, to: nil, from: handlingSender, for: nil))
    r.record("handlingSenderCalls", handlingSender.calls)
    r.record("handlingSenderParentCalls", parent.calls)
}
