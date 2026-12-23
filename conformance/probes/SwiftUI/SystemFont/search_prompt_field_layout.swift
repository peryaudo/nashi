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

@MainActor
func probe_SwiftUI_SystemFont_search_prompt_field_layout(_ r: Recorder) {
    let root = NavigationStack {
        List { Color.clear.frame(height: 40) }
            .navigationTitle("Root")
            .searchable(text: .constant(""), prompt: "Search products")
    }
    present(root) { window in
        let fields = descendants(window).compactMap { $0 as? UISearchTextField }
        r.record("fieldCount", fields.count)
        guard let field = fields.first else { return }
        r.record("fieldFrame", box(field, in: window), as: .geometry)
        r.record("placeholder", field.placeholder ?? "")
        let labels = descendants(field).compactMap { $0 as? UILabel }
        r.record("labelTexts", labels.map { $0.text ?? "" })
        r.record("labelFrames", labels.map { box($0, in: window) }, as: labels.isEmpty ? .value : .geometry)
        r.record("labelColors", labels.map { label -> [Double] in
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            label.textColor.resolvedColor(with: label.traitCollection)
                .getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            return [Double(red), Double(green), Double(blue), Double(alpha)]
        }, as: labels.isEmpty ? .value : .color)
    }
}
