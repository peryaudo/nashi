// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingField: UITextField {
    var events: [String] = []
    override var canResignFirstResponder: Bool {
        events.append("willing")
        return super.canResignFirstResponder
    }
    override func resignFirstResponder() -> Bool {
        events.append("resign")
        return super.resignFirstResponder()
    }
    override func willMove(toWindow newWindow: UIWindow?) {
        events.append(newWindow == nil ? "detach" : "attach")
        super.willMove(toWindow: newWindow)
    }
}

private final class EndDelegate: NSObject, UITextFieldDelegate {
    var allowsEnd = false
    var calls = 0
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        calls += 1
        return allowsEnd
    }
}

@MainActor
func probe_UIKit_TextInput_focus_disable_refusing_field(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let field = CountingField(frame: .zero)
    controller.view.addSubview(field)
    let delegate = EndDelegate()
    field.delegate = delegate
    defer {
        delegate.allowsEnd = true
        field.isEnabled = true
        if field.isFirstResponder { _ = field.resignFirstResponder() }
    }
    r.record("initial", field.becomeFirstResponder())
    field.events.removeAll()
    delegate.calls = 0
    r.record("canResign", field.canResignFirstResponder)
    r.record("queryEvents", field.events)
    r.record("queryDelegateCalls", delegate.calls)
    field.events.removeAll()
    delegate.calls = 0
    field.isEnabled = false
    r.record("focused", field.isFirstResponder)
    r.record("events", field.events)
    r.record("disableDelegateCalls", delegate.calls)
    field.events.removeAll()
    delegate.calls = 0
    r.record("canResignAfterDisable", field.canResignFirstResponder)
    r.record("disabledQueryEvents", field.events)
    r.record("disabledQueryDelegateCalls", delegate.calls)
    r.record("focusedAfterQuery", field.isFirstResponder)
}
