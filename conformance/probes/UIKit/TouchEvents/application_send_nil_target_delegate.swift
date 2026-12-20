// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class NilActionResponderDelegate: UIResponder, UIApplicationDelegate {
    var calls = 0
    @objc func nashiTouchDelegateAction() { calls += 1 }
}

@MainActor
func probe_UIKit_TouchEvents_application_send_nil_target_delegate(_ r: Recorder) {
    let app = UIApplication.shared
    let previous = app.delegate
    defer { app.delegate = previous }
    let delegate = NilActionResponderDelegate()
    app.delegate = delegate
    r.record("delegateIsNext", app.next === delegate)
    r.record("handled", app.sendAction(#selector(NilActionResponderDelegate.nashiTouchDelegateAction),
                                       to: nil, from: nil, for: nil))
    r.record("calls", delegate.calls)
}
