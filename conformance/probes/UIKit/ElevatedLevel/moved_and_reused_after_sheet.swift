// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.03) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

@MainActor
private func keyWindow() -> UIWindow? {
    (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow
}

/// A window of the screen's size in the given style, showing the root controller.
@MainActor
private func makeWindow(_ style: UIUserInterfaceStyle, _ root: UIViewController) -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    window.overrideUserInterfaceStyle = style
    window.rootViewController = root
    window.makeKeyAndVisible()
    settle(window)
    return window
}

@MainActor
private func close(_ window: UIWindow) {
    if window.rootViewController?.presentedViewController != nil {
        var done = false
        window.rootViewController?.dismiss(animated: false) { done = true }
        _ = ProbeRunLoop.run(until: { done }, timeout: 0.1)
    }
    window.isHidden = true
    window.rootViewController = nil
}

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
}

@MainActor
private func level(_ view: UIView) -> Int { view.traitCollection.userInterfaceLevel.rawValue }

@MainActor
private func level(_ controller: UIViewController) -> [Int] {
    [controller.traitCollection.userInterfaceLevel.rawValue,
     controller.viewIfLoaded?.traitCollection.userInterfaceLevel.rawValue ?? -9]
}

@MainActor
private func resolved(_ color: UIColor, _ view: UIView) -> [Double] {
    rgba(color.resolvedColor(with: view.traitCollection))
}

@MainActor
@discardableResult
private func show(_ modal: UIViewController, from presenter: UIViewController,
                  as style: UIModalPresentationStyle, in window: UIWindow) -> Bool {
    modal.modalPresentationStyle = style
    var done = false
    presenter.present(modal, animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.15)
    settle(window)
    return done
}

@MainActor
private func hide(_ modal: UIViewController, in window: UIWindow) {
    var done = false
    modal.dismiss(animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.15)
    settle(window)
}

@MainActor
private final class Calls {
    var entries: [[Int]] = []
}

@MainActor
func probe_UIKit_ElevatedLevel_moved_and_reused_after_sheet(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    let root = UIViewController()
    let window = makeWindow(.dark, root)
    let moved = UIView(frame: CGRect(x: 10, y: 80, width: 80, height: 80))
    let calls = Calls()
    _ = moved.registerForTraitChanges([UITraitUserInterfaceLevel.self]) { (view: UIView, previous: UITraitCollection) in
        calls.entries.append([previous.userInterfaceLevel.rawValue,
                              view.traitCollection.userInterfaceLevel.rawValue])
    }
    root.view.addSubview(moved)
    settle(window)
    let modal = UIViewController()
    show(modal, from: root, as: .pageSheet, in: window)
    r.record("onRoot", [level(moved), calls.entries.count])
    modal.view.addSubview(moved)
    r.record("intoSheetAtOnce", level(moved))
    settle(window)
    r.record("intoSheet", level(moved))
    r.record("intoSheetCalls", calls.entries)
    r.record("intoSheetResolved", resolved(.systemBackground, moved), as: .color)
    calls.entries = []
    root.view.addSubview(moved)
    r.record("backAtOnce", level(moved))
    settle(window)
    r.record("back", level(moved))
    r.record("backCalls", calls.entries)
    hide(modal, in: window)
    show(modal, from: root, as: .fullScreen, in: window)
    r.record("sheetThenFull", level(modal))
    hide(modal, in: window)
    show(modal, from: root, as: .pageSheet, in: window)
    hide(modal, in: window)
    r.record("dismissedAgain", level(modal))
    root.addChild(modal)
    modal.view.frame = CGRect(x: 10, y: 200, width: 100, height: 100)
    root.view.addSubview(modal.view)
    modal.didMove(toParent: root)
    settle(window)
    r.record("sheetThenChild", level(modal))
    modal.willMove(toParent: nil)
    modal.view.removeFromSuperview()
    modal.removeFromParent()
    show(modal, from: root, as: .pageSheet, in: window)
    hide(modal, in: window)
    modal.view.frame = window.bounds
    window.rootViewController = modal
    settle(window)
    r.record("sheetThenRoot", level(modal))
    close(window)
}
