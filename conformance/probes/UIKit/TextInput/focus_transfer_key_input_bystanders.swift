// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private class CountingView: UIView {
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
}

private final class InputView: CountingView, UIKeyInput {
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

private final class CountingField: UITextField {
    var onEligibility: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        onEligibility?()
        return super.canBecomeFirstResponder
    }
}

@MainActor
func probe_UIKit_TextInput_focus_transfer_key_input_bystanders(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let otherWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let otherController = UIViewController()
    window.rootViewController = controller
    otherWindow.rootViewController = otherController

    let incumbent = InputView(frame: .zero)
    let candidate = InputView(frame: .zero)
    let keyInputBystander = InputView(frame: .zero)
    let plainBystander = CountingView(frame: .zero)
    let fieldBystander = CountingField(frame: .zero)
    let otherBystander = InputView(frame: .zero)
    let localViews: [UIView] = [incumbent, candidate, keyInputBystander, plainBystander, fieldBystander]
    for view in localViews { controller.view.addSubview(view) }
    otherController.view.addSubview(otherBystander)
    otherWindow.isHidden = false
    window.makeKeyAndVisible()
    defer {
        if incumbent.isFirstResponder { _ = incumbent.resignFirstResponder() }
        if candidate.isFirstResponder { _ = candidate.resignFirstResponder() }
        otherWindow.isHidden = true
        window.isHidden = true
        original?.makeKey()
    }

    var phase = "before"
    var transferOrder: [String] = []
    var readsBefore: [String: Int] = [:]
    var readsDuring: [String: Int] = [:]
    var readsAfter: [String: Int] = [:]
    func eligibility(_ name: String) {
        if phase == "before" {
            readsBefore[name, default: 0] += 1
        } else if phase == "during" {
            readsDuring[name, default: 0] += 1
        } else {
            readsAfter[name, default: 0] += 1
        }
        if name == "candidate" || name == "incumbent" {
            transferOrder.append(name + "Eligibility")
        }
    }
    incumbent.onEligibility = { eligibility("incumbent") }
    candidate.onEligibility = { eligibility("candidate") }
    keyInputBystander.onEligibility = { eligibility("keyInputBystander") }
    plainBystander.onEligibility = { eligibility("plainBystander") }
    fieldBystander.onEligibility = { eligibility("fieldBystander") }
    otherBystander.onEligibility = { eligibility("otherWindowBystander") }
    incumbent.onResignationEligibility = { transferOrder.append("canResign") }
    incumbent.onResign = {
        transferOrder.append("resign")
        phase = "during"
    }
    incumbent.onResignReturn = {
        transferOrder.append("resignReturned")
        phase = "after"
    }
    r.record("initial", incumbent.becomeFirstResponder())
    phase = "before"
    readsBefore.removeAll()
    readsDuring.removeAll()
    readsAfter.removeAll()
    transferOrder.removeAll()

    r.record("transfer", candidate.becomeFirstResponder())
    r.record("order", transferOrder)
    let names = ["incumbent", "candidate", "keyInputBystander", "plainBystander", "fieldBystander", "otherWindowBystander"]
    for name in names {
        r.record(name + "EligibilityReads", [readsBefore[name, default: 0], readsDuring[name, default: 0], readsAfter[name, default: 0]])
    }
    r.record("focused", [incumbent.isFirstResponder, candidate.isFirstResponder])
}
