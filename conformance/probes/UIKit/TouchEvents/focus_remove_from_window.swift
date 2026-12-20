// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class RemovalInput: UIView, UIKeyInput {
    var permitsResignation = true
    var resignationQueries = 0
    var resignationCalls = 0
    override var canBecomeFirstResponder: Bool { true }
    override var canResignFirstResponder: Bool {
        resignationQueries += 1
        return permitsResignation
    }
    override func resignFirstResponder() -> Bool {
        resignationCalls += 1
        return super.resignFirstResponder()
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

@MainActor
func probe_UIKit_TouchEvents_focus_remove_from_window(_ r: Recorder) {
    for permitsResignation in [true, false] {
        let key = permitsResignation ? "willing" : "refusing"
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
        let controller = UIViewController()
        let field = RemovalInput(frame: CGRect(x: 20, y: 30, width: 100, height: 40))
        controller.view.addSubview(field)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        defer {
            field.permitsResignation = true
            if field.isFirstResponder { _ = field.resignFirstResponder() }
            window.isHidden = true
        }

        r.record(key + "Acquired", field.becomeFirstResponder())
        r.record(key + "FocusedBefore", field.isFirstResponder)
        field.permitsResignation = permitsResignation
        field.resignationQueries = 0
        field.resignationCalls = 0
        field.removeFromSuperview()
        r.record(key + "WindowAfterRemoval", field.window != nil)
        r.record(key + "FocusedAfterRemoval", field.isFirstResponder)
        r.record(key + "QueriesAfterRemoval", field.resignationQueries)
        r.record(key + "CallsAfterRemoval", field.resignationCalls)

        controller.view.addSubview(field)
        r.record(key + "WindowAfterReattachment", field.window === window)
        r.record(key + "FocusedAfterReattachment", field.isFirstResponder)
        r.record(key + "QueriesAfterReattachment", field.resignationQueries)
        r.record(key + "CallsAfterReattachment", field.resignationCalls)
    }
}
