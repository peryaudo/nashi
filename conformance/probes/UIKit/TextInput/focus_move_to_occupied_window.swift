// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingInputView: UIView, UIKeyInput {
    var resignationCalls = 0
    var resignationQueries = 0
    override var canBecomeFirstResponder: Bool { true }
    override var canResignFirstResponder: Bool {
        resignationQueries += 1
        return true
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
func probe_UIKit_TextInput_focus_move_to_occupied_window(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let firstWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let secondWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 220, height: 220))
    let firstController = UIViewController()
    let secondController = UIViewController()
    let first = CountingInputView(frame: CGRect(x: 10, y: 30, width: 100, height: 40))
    let second = CountingInputView(frame: CGRect(x: 10, y: 90, width: 100, height: 40))
    firstController.view.addSubview(first)
    secondController.view.addSubview(second)
    firstWindow.rootViewController = firstController
    secondWindow.rootViewController = secondController
    firstWindow.makeKeyAndVisible()
    defer {
        firstController.view.addSubview(first)
        if first.isFirstResponder { _ = first.resignFirstResponder() }
        if second.isFirstResponder { _ = second.resignFirstResponder() }
        secondWindow.isHidden = true
        firstWindow.isHidden = true
        original?.makeKey()
    }

    r.record("firstAcquired", first.becomeFirstResponder())
    secondWindow.makeKeyAndVisible()
    r.record("secondAcquired", second.becomeFirstResponder())
    r.record("focusedBeforeMove", [first.isFirstResponder, second.isFirstResponder])
    first.resignationCalls = 0
    first.resignationQueries = 0
    second.resignationCalls = 0
    second.resignationQueries = 0

    secondController.view.addSubview(first)
    r.record("moved", first.window === secondWindow)
    r.record("focusedAfterMove", [first.isFirstResponder, second.isFirstResponder])
    r.record("moverResignation", [first.resignationCalls, first.resignationQueries])
    r.record("incumbentResignation", [second.resignationCalls, second.resignationQueries])
}
