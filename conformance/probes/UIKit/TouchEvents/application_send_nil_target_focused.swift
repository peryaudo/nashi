// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class FocusedActionInput: UIView, UIKeyInput {
    var commonCalls = 0
    override var canBecomeFirstResponder: Bool { true }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}

    @objc func nashiFocusCommonAction() { commonCalls += 1 }
}

private final class FocusedActionSenderParent: UIView {
    var commonCalls = 0
    var senderOnlyCalls = 0

    @objc func nashiFocusCommonAction() { commonCalls += 1 }
    @objc func nashiFocusSenderOnlyAction() { senderOnlyCalls += 1 }
}

@MainActor
func probe_UIKit_TouchEvents_application_send_nil_target_focused(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let focused = FocusedActionInput(frame: CGRect(x: 10, y: 20, width: 100, height: 40))
    let senderParent = FocusedActionSenderParent(frame: CGRect(x: 10, y: 80, width: 120, height: 80))
    let sender = UIView(frame: CGRect(x: 5, y: 5, width: 70, height: 40))
    senderParent.addSubview(sender)
    controller.view.addSubview(focused)
    controller.view.addSubview(senderParent)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        if focused.isFirstResponder { _ = focused.resignFirstResponder() }
        window.isHidden = true
    }

    r.record("acquired", focused.becomeFirstResponder())
    r.record("focusedBefore", focused.isFirstResponder)
    r.record("senderNextIsParent", sender.next === senderParent)
    let app = UIApplication.shared
    let common = #selector(FocusedActionInput.nashiFocusCommonAction)
    r.record("commonHandled", app.sendAction(common, to: nil, from: sender, for: nil))
    r.record("commonFocusedCalls", focused.commonCalls)
    r.record("commonSenderParentCalls", senderParent.commonCalls)
    r.record("focusedAfterCommon", focused.isFirstResponder)

    let senderOnly = #selector(FocusedActionSenderParent.nashiFocusSenderOnlyAction)
    r.record("senderOnlyHandled", app.sendAction(senderOnly, to: nil, from: sender, for: nil))
    r.record("senderOnlyParentCalls", senderParent.senderOnlyCalls)
    r.record("focusedAfterSenderOnly", focused.isFirstResponder)
}
