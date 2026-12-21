// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

private struct HostedTitle: View {
    let title: String
    let large: Bool

    var body: some View {
        NavigationStack {
            List { Text("Content") }
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(large ? .large : .inline)
        }
    }
}

@MainActor
final class AccessibilityAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var samples: [(String, UIView)] = []
    private var previousRecord: String?
    private var sampler: Timer?
    private let titles = ["UIKit inline", "UIKit large", "SwiftUI inline", "SwiftUI large"]

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        let ordinary = UILabel(frame: CGRect(x: 20, y: 210, width: 150, height: 24))
        ordinary.text = "Ordinary label"
        let empty = UILabel(frame: CGRect(x: 20, y: 240, width: 150, height: 24))
        empty.text = ""
        let plain = UIView(frame: CGRect(x: 20, y: 270, width: 150, height: 24))
        let toggle = UISwitch(frame: CGRect(x: 210, y: 210, width: 63, height: 28))
        toggle.isOn = true
        let slider = UISlider(frame: CGRect(x: 210, y: 250, width: 150, height: 30))
        slider.value = 0.25
        let segments = UISegmentedControl(items: ["One", "Two"])
        segments.frame = CGRect(x: 210, y: 290, width: 150, height: 32)
        segments.selectedSegmentIndex = 1
        let image = UIImageView(frame: CGRect(x: 20, y: 300, width: 100, height: 30))
        samples = [("ordinaryLabel", ordinary), ("emptyLabel", empty), ("plainView", plain),
                   ("switch", toggle), ("slider", slider), ("segments", segments), ("image", image)]

        for (index, title) in titles.enumerated() {
            let large = index % 2 == 1
            let child: UIViewController
            if index < 2 {
                let content = UIViewController()
                content.title = title
                content.navigationItem.largeTitleDisplayMode = large ? .always : .never
                let navigation = UINavigationController(rootViewController: content)
                navigation.navigationBar.prefersLargeTitles = large
                child = navigation
            } else {
                child = UIHostingController(rootView: HostedTitle(title: title, large: large))
            }
            controller.addChild(child)
            child.view.frame = CGRect(x: 0, y: index < 2 ? CGFloat(index) * 100 : 350 + CGFloat(index - 2) * 200,
                                      width: window.bounds.width, height: index < 2 ? 100 : 200)
            controller.view.addSubview(child.view)
            child.didMove(toParent: controller)
        }
        for (_, view) in samples { controller.view.addSubview(view) }
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        sample()
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
        if sampler == nil {
            let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.sample() }
            }
            sampler = timer
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func descendants(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { descendants($0) }
    }

    private func rectangle(_ rect: CGRect) -> [Any] {
        [rect.minX, rect.minY, rect.width, rect.height].map { component -> Any in
            let number = Double(component)
            if number.isNaN { return "NaN" }
            if number.isInfinite { return number < 0 ? "-Infinity" : "+Infinity" }
            return number
        }
    }

    private func fields(_ view: UIView, in window: UIWindow) -> [String: Any] {
        ["isElement": view.isAccessibilityElement,
         "label": view.accessibilityLabel as Any? ?? NSNull(),
         "value": view.accessibilityValue as Any? ?? NSNull(),
         "traits": String(view.accessibilityTraits.rawValue),
         "frame": rectangle(view.accessibilityFrame),
         "rootFrame": rectangle(view.convert(view.bounds, to: window)),
         "hidden": view.isHidden]
    }

    private func sample() {
        guard let window else { return }
        window.layoutIfNeeded()
        var record: [String: Any] = ["window": rectangle(window.frame)]
        for (name, view) in samples { record[name] = fields(view, in: window) }
        let labels = descendants(window).compactMap { $0 as? UILabel }
        for title in titles {
            record[title] = labels.filter { $0.text == title }.map { label in
                var values = fields(label, in: window)
                values["fontSize"] = Double(label.font.pointSize)
                return values
            }
        }
        do {
            let bytes = try JSONSerialization.data(withJSONObject: record, options: [.sortedKeys])
            let line = String(decoding: bytes, as: UTF8.self)
            if line != previousRecord {
                previousRecord = line
                print("NASHI_LAUNCH: " + line)
                fflush(nil)
            }
        } catch {
            fatalError("Accessibility sample could not be serialized: \(error)")
        }
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AccessibilityAppDelegate.self))
