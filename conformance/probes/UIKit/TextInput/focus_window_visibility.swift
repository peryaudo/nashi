// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class InputView: UIView, UIKeyInput {
    var eligible = true
    var willing = true
    var acquisitionQueries = 0
    var resignationQueries = 0
    var resignationCalls = 0
    override var canBecomeFirstResponder: Bool {
        acquisitionQueries += 1
        return eligible
    }
    override var canResignFirstResponder: Bool {
        resignationQueries += 1
        return willing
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
func probe_UIKit_TextInput_focus_window_visibility(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let firstWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let secondWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 220, height: 220))
    let firstController = UIViewController()
    let secondController = UIViewController()
    let first = InputView(frame: CGRect(x: 10, y: 30, width: 100, height: 40))
    let second = InputView(frame: CGRect(x: 10, y: 30, width: 100, height: 40))
    firstController.view.addSubview(first)
    secondController.view.addSubview(second)
    firstWindow.rootViewController = firstController
    secondWindow.rootViewController = secondController
    firstWindow.makeKeyAndVisible()
    defer {
        if first.isFirstResponder { _ = first.resignFirstResponder() }
        if second.isFirstResponder { _ = second.resignFirstResponder() }
        secondWindow.isHidden = true
        firstWindow.isHidden = true
        original?.makeKey()
    }
    r.record("hiddenWindow", [secondWindow.isHidden, secondWindow.isKeyWindow])
    r.record("hiddenResult", second.becomeFirstResponder())
    r.record("hiddenFocused", second.isFirstResponder)
    if second.isFirstResponder { _ = second.resignFirstResponder() }
    secondWindow.isHidden = false
    r.record("shownWindow", [secondWindow.isHidden, secondWindow.isKeyWindow])
    r.record("nonKeyResult", second.becomeFirstResponder())
    r.record("nonKeyFocused", second.isFirstResponder)
}
