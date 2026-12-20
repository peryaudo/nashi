// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingInput: UIView, UIKeyInput {
    var reads = 0
    override var canBecomeFirstResponder: Bool {
        reads += 1
        return true
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

private final class CountingField: UITextField {
    var reads = 0
    override var canBecomeFirstResponder: Bool {
        reads += 1
        return super.canBecomeFirstResponder
    }
}

private final class BeginDelegate: NSObject, UITextFieldDelegate {
    var calls = 0
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        calls += 1
        return true
    }
}

@MainActor
func probe_UIKit_TextInput_focus_previously_shown_window_queries(_ r: Recorder) {
    let input = CountingInput(frame: .zero)
    let field = CountingField(frame: .zero)
    let delegate = BeginDelegate()
    field.delegate = delegate
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    controller.view.addSubview(input)
    controller.view.addSubview(field)
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    r.record("shownAttached", [input.window === window, field.window === window])
    window.isHidden = true
    r.record("hidden", window.isHidden)
    r.record("attached", [input.window === window, field.window === window])
    input.reads = 0
    r.record("inputAcquired", input.becomeFirstResponder())
    r.record("inputReads", input.reads)
    r.record("inputFocused", input.isFirstResponder)
    if input.isFirstResponder { _ = input.resignFirstResponder() }

    field.reads = 0
    delegate.calls = 0
    r.record("fieldAcquired", field.becomeFirstResponder())
    r.record("fieldReads", field.reads)
    r.record("delegateCalls", delegate.calls)
    r.record("fieldFocused", field.isFirstResponder)
    if field.isFirstResponder { _ = field.resignFirstResponder() }
}
