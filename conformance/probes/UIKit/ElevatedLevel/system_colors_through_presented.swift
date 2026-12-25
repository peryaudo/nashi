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

private let colors: [(String, UIColor)] = [
    ("systemBackground", .systemBackground),
    ("secondaryBackground", .secondarySystemBackground),
    ("tertiaryBackground", .tertiarySystemBackground),
    ("groupedBackground", .systemGroupedBackground),
    ("secondaryGrouped", .secondarySystemGroupedBackground),
    ("tertiaryGrouped", .tertiarySystemGroupedBackground),
    ("label", .label), ("secondaryLabel", .secondaryLabel),
    ("tertiaryLabel", .tertiaryLabel), ("quaternaryLabel", .quaternaryLabel),
    ("fill", .systemFill), ("secondaryFill", .secondarySystemFill),
    ("tertiaryFill", .tertiarySystemFill), ("quaternaryFill", .quaternarySystemFill),
    ("separator", .separator), ("opaqueSeparator", .opaqueSeparator),
]

private final class Current: UIView {
    var drawn: [String: [Double]] = [:]
    override func draw(_ rect: CGRect) {
        for (name, color) in colors {
            drawn[name] = rgba(color.resolvedColor(with: UITraitCollection.current))
        }
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_system_colors_through_presented(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    for (style, value) in [("light", UIUserInterfaceStyle.light), ("dark", .dark)] {
        autoreleasepool {
            let root = UIViewController()
            let window = makeWindow(value, root)
            let lower = UIViewController()
            show(lower, from: root, as: .pageSheet, in: window)
            let upper = UIViewController()
            show(upper, from: lower, as: .pageSheet, in: window)
            let cover = UIViewController()
            show(cover, from: upper, as: .fullScreen, in: window)
            r.record(style + "cover", Dictionary(uniqueKeysWithValues: colors.map { ($0.0, resolved($0.1, cover.view)) }),
                     as: .color)
            hide(cover, in: window)
            let probeView = Current(frame: CGRect(x: 10, y: 80, width: 40, height: 40))
            upper.view.addSubview(probeView)
            settle(window)
            probeView.layer.displayIfNeeded()
            r.record(style + "stacked", Dictionary(uniqueKeysWithValues: colors.map { ($0.0, resolved($0.1, upper.view)) }),
                     as: .color)
            r.record(style + "stackedInDraw", probeView.drawn, as: .color)
            close(window)
        }
    }
}
