// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func box(_ view: UIView, in window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func present<V: View>(_ root: V, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    inspect(window)
}

private struct Listed: View {
    var body: some View {
        List { Color.clear.frame(height: 40) }.navigationTitle(" ")
    }
}

private struct Painted: View {
    let color: UIColor
    var body: some View {
        Color(color).ignoresSafeArea().navigationTitle(" ")
    }
}

@MainActor
private func layout<V: View>(_ r: Recorder, _ label: String, _ root: V) {
    present(root) { window in
        let bar = descendants(window).compactMap { $0 as? UINavigationBar }.first
        r.record(label + "HasBar", bar != nil)
        if let bar {
            let parts = descendants(bar).map { box($0, in: window) + [Double($0.layer.cornerRadius)] }
            r.record(label + "BarViews", parts, as: .geometry)
        }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_toolbar_letter_button_layout(_ r: Recorder) {
    layout(r, "grouped", NavigationStack { Listed().toolbar { ToolbarItem { Button(action: {}, label: { Text("A") }) } } })
    let paint = UIColor(red: 0.13, green: 0.41, blue: 0.77, alpha: 1)
    layout(r, "painted", NavigationStack { Painted(color: paint).toolbar { ToolbarItem { Button(action: {}, label: { Text("A") }) } } })
}
