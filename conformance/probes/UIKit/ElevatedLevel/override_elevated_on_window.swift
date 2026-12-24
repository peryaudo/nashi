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
func probe_UIKit_ElevatedLevel_override_elevated_on_window(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    let window = makeWindow(.dark)
    window.traitOverrides.userInterfaceLevel = .elevated
    let root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    let child = UIViewController()
    root.addChild(child)
    child.view.frame = CGRect(x: 10, y: 80, width: 100, height: 100)
    root.view.addSubview(child.view)
    child.didMove(toParent: root)
    settle(window)
    r.record("before", levels([("root", root), ("rootChild", child)], [], window))
    let modal = UIViewController()
    let inner = UIViewController()
    modal.addChild(inner)
    inner.view.frame = CGRect(x: 10, y: 80, width: 100, height: 100)
    modal.view.addSubview(inner.view)
    inner.didMove(toParent: modal)
    r.record("completed", show(modal, from: root, as: .fullScreen, in: window))
    r.record("presented", levels([("root", root), ("presented", modal), ("presentedChild", inner)], [], window))
    r.record("resolved", background(modal), as: .color)
    let next = UIViewController()
    r.record("nextCompleted", show(next, from: modal, as: .pageSheet, in: window))
    r.record("next", levels([("presented", modal), ("next", next)], [], window))
    hide(next, in: window)
    hide(modal, in: window)
    window.isHidden = true
    window.rootViewController = nil
}
