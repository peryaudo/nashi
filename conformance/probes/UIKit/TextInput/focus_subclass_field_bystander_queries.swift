// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class InputView: UIView, UIKeyInput {
    var onEligibility: (() -> Void)?
    var onResignationEligibility: (() -> Void)?
    var onResign: (() -> Void)?
    var onResignReturn: (() -> Void)?

    override var canBecomeFirstResponder: Bool {
        onEligibility?()
        return true
    }
    override var canResignFirstResponder: Bool {
        onResignationEligibility?()
        return true
    }
    override func resignFirstResponder() -> Bool {
        onResign?()
        let result = super.resignFirstResponder()
        onResignReturn?()
        return result
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

private final class BeginDelegate: NSObject, UITextFieldDelegate {
    var onBegin: (() -> Void)?
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        onBegin?()
        return true
    }
}

private final class CountingField: UITextField {
    var onEligibility: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        onEligibility?()
        return super.canBecomeFirstResponder
    }
}

@MainActor
func probe_UIKit_TextInput_focus_subclass_field_bystander_queries(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    let incumbent = InputView(frame: CGRect(x: 10, y: 10, width: 100, height: 40))
    let field = CountingField(frame: CGRect(x: 10, y: 60, width: 100, height: 40))
    let bystander = InputView(frame: CGRect(x: 10, y: 110, width: 100, height: 40))
    controller.view.addSubview(incumbent)
    controller.view.addSubview(field)
    controller.view.addSubview(bystander)
    let delegate = BeginDelegate()
    field.delegate = delegate
    window.makeKeyAndVisible()
    defer {
        if field.isFirstResponder { _ = field.resignFirstResponder() }
        if incumbent.isFirstResponder { _ = incumbent.resignFirstResponder() }
        if bystander.isFirstResponder { _ = bystander.resignFirstResponder() }
        field.delegate = nil
        window.isHidden = true
        original?.makeKey()
    }

    var log: [String] = []
    incumbent.onEligibility = { log.append("incumbentEligibility") }
    incumbent.onResignationEligibility = { log.append("incumbentCanResign") }
    incumbent.onResign = { log.append("incumbentResign") }
    incumbent.onResignReturn = { log.append("incumbentResignReturned") }
    bystander.onEligibility = { log.append("bystanderEligibility") }
    bystander.onResignationEligibility = { log.append("bystanderCanResign") }
    bystander.onResign = { log.append("bystanderResign") }
    bystander.onResignReturn = { log.append("bystanderResignReturned") }
    delegate.onBegin = { log.append("fieldShouldBegin") }
    field.onEligibility = { log.append("fieldEligibility") }

    r.record("attached", [incumbent.window === window, field.window === window, bystander.window === window])
    r.record("visible", [!window.isHidden, !incumbent.isHidden, !field.isHidden, !bystander.isHidden])
    r.record("beforeInitial", [incumbent.isFirstResponder, field.isFirstResponder, bystander.isFirstResponder])
    log.removeAll()
    r.record("initialAcquired", field.becomeFirstResponder())
    r.record("initialOrder", log)
    r.record("initialFocused", [incumbent.isFirstResponder, field.isFirstResponder, bystander.isFirstResponder])
    r.record("fieldResigned", field.resignFirstResponder())

    r.record("incumbentAcquired", incumbent.becomeFirstResponder())
    r.record("beforeTransfer", [incumbent.isFirstResponder, field.isFirstResponder, bystander.isFirstResponder])
    log.removeAll()
    r.record("transferAcquired", field.becomeFirstResponder())
    r.record("transferOrder", log)
    r.record("transferFocused", [incumbent.isFirstResponder, field.isFirstResponder, bystander.isFirstResponder])
}
