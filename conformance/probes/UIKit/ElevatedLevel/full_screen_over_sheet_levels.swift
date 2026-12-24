// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.04) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

@MainActor
private func makeWindow(_ style: UIUserInterfaceStyle) -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    window.overrideUserInterfaceStyle = style
    return window
}

@MainActor
private func keyWindow() -> UIWindow? {
    (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow
}

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
@discardableResult
private func show(_ modal: UIViewController, from presenter: UIViewController,
                  as style: UIModalPresentationStyle, in window: UIWindow) -> Bool {
    modal.modalPresentationStyle = style
    var done = false
    presenter.present(modal, animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.2)
    settle(window)
    return done
}

@MainActor
private func hide(_ modal: UIViewController, in window: UIWindow) {
    var done = false
    modal.dismiss(animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.2)
    settle(window)
}

@MainActor
private func levels(_ controllers: [(String, UIViewController)], _ views: [(String, UIView)],
                    _ window: UIWindow) -> [String: Int] {
    var found = ["window": window.traitCollection.userInterfaceLevel.rawValue]
    for (name, controller) in controllers {
        found[name] = controller.traitCollection.userInterfaceLevel.rawValue
        found[name + "View"] = controller.view.traitCollection.userInterfaceLevel.rawValue
    }
    for (name, view) in views {
        found[name] = view.traitCollection.userInterfaceLevel.rawValue
    }
    return found
}

@MainActor
private func background(_ controller: UIViewController) -> [Double] {
    rgba(UIColor.systemBackground.resolvedColor(with: controller.view.traitCollection))
}

@MainActor
func probe_UIKit_ElevatedLevel_full_screen_over_sheet_levels(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    for (name, style) in [("light", UIUserInterfaceStyle.light), ("dark", .dark)] {
        autoreleasepool {
            let window = makeWindow(style)
            let root = UIViewController()
            window.rootViewController = root
            window.makeKeyAndVisible()
            settle(window)
            let lower = UIViewController()
            let upper = UIViewController()
            r.record(name + "LowerCompleted", show(lower, from: root, as: .pageSheet, in: window))
            r.record(name + "One", levels([("root", root), ("lower", lower)], [], window))
            r.record(name + "UpperCompleted", show(upper, from: lower, as: .fullScreen, in: window))
            r.record(name + "Two", levels([("root", root), ("lower", lower), ("upper", upper)], [], window))
            r.record(name + "UpperResolved", background(upper), as: .color)
            r.record(name + "LowerResolved", background(lower), as: .color)
            hide(upper, in: window)
            r.record(name + "TopDismissed", levels([("root", root), ("lower", lower), ("upper", upper)], [], window))
            hide(lower, in: window)
            window.isHidden = true
            window.rootViewController = nil
        }
    }
}
