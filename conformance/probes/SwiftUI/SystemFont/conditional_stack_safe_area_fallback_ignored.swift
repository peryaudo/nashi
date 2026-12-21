// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                let insets = proxy.safeAreaInsets
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                    Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)
                ]])
            }
        }
    }
}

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
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private struct ConditionalStack: View {
    let showList: Bool
    var body: some View {
        NavigationStack {
            if showList {
                List {
                    NavigationLink(value: 1) { Color.red.frame(height: 60).measured("row1") }
                    NavigationLink(value: 2) { Color.red.frame(height: 60).measured("row2") }
                }
                .measured("list")
                .navigationDestination(for: Int.self) { _ in EmptyView() }
                .navigationTitle("Root")
                .searchable(text: .constant(""))
                .refreshable { }
            } else {
                Color.red.measured("fallback").navigationTitle("Root")
            }
        }
        .measured("stack")
    }
}

@MainActor
func probe_SwiftUI_SystemFont_conditional_stack_safe_area_fallback_ignored(_ r: Recorder) {
    let journal = Journal()
    let root = ConditionalStack(showList: false).ignoresSafeArea().measured("outer")
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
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
    r.record("frames", journal.frames, as: .geometry)
    let views = descendants(host.view)
    let bars = views.compactMap { $0 as? UINavigationBar }
    let titles = views.compactMap { $0 as? UILabel }.filter { $0.text == "Root" }
    r.record("barFrames", bars.map { frame($0, in: window) }, as: .geometry)
    r.record("titleFrames", titles.map { frame($0, in: window) }, as: .geometry)
    r.record("titleHidden", titles.map { $0.isHidden })
    let insets = host.view.safeAreaInsets
    r.record("hostInsets", [Double(insets.top), Double(insets.left), Double(insets.bottom),
        Double(insets.right)], as: .geometry)
    r.snapshotCurrent("hierarchy", host.view)
}
