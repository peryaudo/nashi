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
private func frame(_ view: UIView, in window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
func probe_SwiftUI_SystemFont_navigation_title_width_words(_ r: Recorder) {
    let title = "Office AVATAR"
    let samples = ["Countries", "Office AVATAR", "Wi-Fi Settings", "0123456789", "Population: 123,456", "The quick brown fox", "WWW iii", "A B  C", "affinity", "minimum", "(Hello!)"]
    let root = NavigationStack {
        List { Color.red.frame(height: 40) }.navigationTitle(title)
    }
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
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
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    let labels = descendants(host.view).compactMap { $0 as? UILabel }.filter { $0.text == title }
    r.record("labelCount", labels.count)
    for (index, label) in labels.enumerated() {
        guard let font = label.font else { continue }
        let key = "label" + String(index)
        r.record(key + ".pointSize", Double(font.pointSize))
        r.record(key + ".frame", frame(label, in: window), as: .geometry)
        r.record(key + ".hidden", label.isHidden)
        r.record(key + ".alpha", Double(label.alpha))
        let actual = (title as NSString).size(withAttributes: [.font: font])
        r.record(key + ".titleAdvance", text: TextMeasurement(lines: [
            .init(location: 0, length: title.utf16.count, width: Double(actual.width), height: Double(actual.height))
        ], width: Double(actual.width), height: Double(actual.height)))
        for (sampleIndex, sample) in samples.enumerated() {
            let size = (sample as NSString).size(withAttributes: [.font: font])
            r.record(key + ".sample" + String(sampleIndex), text: TextMeasurement(lines: [
                .init(location: 0, length: sample.utf16.count, width: Double(size.width), height: Double(size.height))
            ], width: Double(size.width), height: Double(size.height)))
        }
    }
    r.record("samples", samples)
}
