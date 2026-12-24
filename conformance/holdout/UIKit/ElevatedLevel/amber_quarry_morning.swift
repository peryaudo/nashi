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

/// For each callback: the level in the receiver's traits, then in the current traits.
@MainActor
private final class Log {
    var entries: [String: [[Int]]] = [:]
    func note(_ key: String, _ traits: UITraitCollection) {
        let pair = [traits.userInterfaceLevel.rawValue,
                    UITraitCollection.current.userInterfaceLevel.rawValue]
        if entries[key]?.last != pair { entries[key, default: []].append(pair) }
    }
}

private final class ContentView: UIView {
    var log: Log?
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.note("layoutSubviews", traitCollection)
    }
    override func draw(_ rect: CGRect) {
        log?.note("draw", traitCollection)
    }
}

private final class Content: UIViewController {
    let log = Log()
    let content = ContentView(frame: CGRect(x: 20, y: 80, width: 100, height: 100))
    override func viewDidLoad() {
        super.viewDidLoad()
        content.log = log
        content.isOpaque = false
        view.addSubview(content)
        log.note("viewDidLoad", traitCollection)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        log.note("viewWillAppear", traitCollection)
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_amber_quarry_morning(_ r: Recorder) {
    let saved = UITraitCollection.current
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    // An empty current collection, so that a callback in which UIKit sets none reads unspecified.
    UITraitCollection.current = UITraitCollection()
    UIView.setAnimationsEnabled(false)
    defer {
        UITraitCollection.current = saved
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
            let modal = Content()
            let carrier = UINavigationController(rootViewController: modal)
            r.record(name + "Completed", show(carrier, from: root, as: .pageSheet, in: window))
            r.record(name + "Style", carrier.modalPresentationStyle.rawValue)
            r.record(name + "Presented", levels([("presented", modal), ("presenter", root), ("carrier", carrier)], [("subview", modal.content)], window))
            r.record(name + "Callbacks", modal.log.entries)
            r.record(name + "Resolved", background(modal), as: .color)
            hide(carrier, in: window)
            r.record(name + "Dismissed", levels([("dismissed", modal), ("presenter", root)],
                                                [("subview", modal.content)], window))
            window.isHidden = true
            window.rootViewController = nil
        }
    }
}
