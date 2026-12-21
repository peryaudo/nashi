// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_navigation_inline(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let fallback = original == nil ? UIWindow(frame: UIScreen.main.bounds) : nil
    if let fallback {
        fallback.rootViewController = UIViewController()
        fallback.makeKeyAndVisible()
    }
    defer {
        fallback?.isHidden = true
        fallback?.rootViewController = nil
    }
    guard let root = (original ?? fallback)?.rootViewController else {
        r.record("rootAvailable", false)
        return
    }
    r.record("rootAvailable", true)
    let title = "Library"
    let first = UIViewController()
    let second = UIViewController()
    second.title = title
    second.navigationItem.largeTitleDisplayMode = .never
    let controller = UINavigationController(rootViewController: first)
    controller.navigationBar.prefersLargeTitles = false
    func labels(in view: UIView) -> [UILabel] {
        var found: [UILabel] = []
        if let label = view as? UILabel, label.text == title { found.append(label) }
        for child in view.subviews { found.append(contentsOf: labels(in: child)) }
        return found
    }
    func record(_ key: String) {
        controller.view.layoutIfNeeded()
        let titles = labels(in: controller.view)
        r.record(key + ".element", titles.map { $0.isAccessibilityElement })
        r.record(key + ".label", titles.map { $0.accessibilityLabel })
        r.record(key + ".traits", titles.map { $0.accessibilityTraits.rawValue })
    }
    root.addChild(controller)
    controller.view.frame = root.view.bounds
    root.view.addSubview(controller.view)
    controller.didMove(toParent: root)
    defer {
        controller.willMove(toParent: nil)
        controller.view.removeFromSuperview()
        controller.removeFromParent()
    }
    root.view.layoutIfNeeded()
    controller.pushViewController(second, animated: false)
    root.view.layoutIfNeeded()
    record("layout")
    ProbeRunLoop.turn(1)
    record("nextTurn")
}
