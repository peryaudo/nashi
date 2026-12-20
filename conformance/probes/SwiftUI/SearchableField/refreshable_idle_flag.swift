// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct ListFrame: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

private final class Journal: @unchecked Sendable {
    var bodies = 0
    var refreshes = 0
    var frame: CGRect = .zero

    @MainActor func refresh() { refreshes += 1 }
}

private struct Root: View {
    let journal: Journal

    var body: some View {
        journal.bodies += 1
        return NavigationStack {
            List {
                Color.red.frame(height: 30)
                Color.red.frame(height: 40)
            }
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: ListFrame.self, value: proxy.frame(in: .global))
                }
            }
            .onPreferenceChange(ListFrame.self) { journal.frame = $0 }
            .navigationTitle("Root")
            .refreshable { await journal.refresh() }
        }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
func probe_SwiftUI_SearchableField_refreshable_idle_flag(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal)
        .font(.custom("BIZUDGothic-Regular", fixedSize: 17))
        .environment(\.locale, Locale(identifier: "en_US")))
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
    let views = descendants(host.view)
    let controls = views.compactMap { $0 as? UIRefreshControl }
    let bars = views.compactMap { $0 as? UINavigationBar }
    let frames = bars.map { bar -> [Double] in
        let rect = bar.convert(bar.bounds, to: window)
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }
    let rect = journal.frame
    r.record("listFrame", [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)], as: .geometry)
    r.record("barFrames", frames, as: frames.isEmpty ? .value : .geometry)
    r.record("isRefreshing", controls.map { $0.isRefreshing })
    r.record("refreshes", journal.refreshes)
    r.record("bodies", journal.bodies)
    let restingFields = views.compactMap { $0 as? UISearchTextField }
    let restingRefreshControls = views.compactMap { $0 as? UIRefreshControl }
    r.record("restingFieldFrames", restingFields.map { view -> [Double] in
        let rect = view.convert(view.bounds, to: window)
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }, as: restingFields.isEmpty ? .value : .geometry)
    r.record("restingRefreshFrames", restingRefreshControls.map { view -> [Double] in
        let rect = view.convert(view.bounds, to: window)
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }, as: restingRefreshControls.isEmpty ? .value : .geometry)
}
