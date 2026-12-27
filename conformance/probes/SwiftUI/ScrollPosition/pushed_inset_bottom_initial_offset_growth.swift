// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
}

@Observable
private final class Model {
    var path: [Int] = []
    var count = 3
}

private struct Destination: View {
    let journal: Journal
    let model: Model

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<model.count, id: \.self) { index in
                    Color.clear
                        .frame(height: 40)
                        .background {
                            GeometryReader { proxy in
                                let rect = proxy.frame(in: .global)
                                let _ = journal.frames["r\(index)"] = [Double(rect.minX), Double(rect.minY),
                                    Double(rect.width), Double(rect.height)]
                                Color.clear
                            }
                        }
                }
            }
        }
            .defaultScrollAnchor(.bottom, for: .initialOffset)
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 50) }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Root: View {
    let journal: Journal
    @Bindable var model: Model

    var body: some View {
        NavigationStack(path: $model.path) {
            Color.clear.navigationDestination(for: Int.self) { _ in
                Destination(journal: journal, model: model)
            }
        }
    }
}

@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let own: [UIScrollView] = (view as? UIScrollView).map { [$0] } ?? []
    return own + view.subviews.flatMap { scrollViews($0) }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Per scroll view: frame in the window, content size, content offset, adjusted content inset and vertical
// scroll indicator insets.
@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ model: Model, _ window: UIWindow) {
    let values: [[Double]] = scrollViews(window).map { scroll -> [Double] in
        let frame = scroll.convert(scroll.bounds, to: window)
        let adjusted = scroll.adjustedContentInset
        let indicator = scroll.verticalScrollIndicatorInsets
        let bounds: [Double] = [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)]
        let content: [Double] = [Double(scroll.contentSize.width), Double(scroll.contentSize.height),
                                 Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)]
        let all: [Double] = [Double(adjusted.top), Double(adjusted.left), Double(adjusted.bottom), Double(adjusted.right)]
        let marks: [Double] = [Double(indicator.top), Double(indicator.left), Double(indicator.bottom),
                               Double(indicator.right)]
        return bounds + content + all + marks
    }
    r.record(phase + ".scrollCount", values.count)
    if !values.isEmpty { r.record(phase + ".scrolls", values, as: .geometry) }
    if let first = journal.frames["r0"] { r.record(phase + ".firstRow", first, as: .geometry) }
    if let last = journal.frames["r\(model.count - 1)"] { r.record(phase + ".lastRow", last, as: .geometry) }
}

@MainActor
func probe_SwiftUI_ScrollPosition_pushed_inset_bottom_initial_offset_growth(_ r: Recorder) {
    let journal = Journal()
    let model = Model()
    let controller = UIHostingController(rootView: Root(journal: journal, model: model)
        .environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window, 0.08)
    model.path = [1]
    settle(window, 0.4)
    capture(r, "short", journal, model, window)
    model.count = 30
    settle(window, 0.2)
    capture(r, "long", journal, model, window)
}
