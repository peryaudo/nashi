// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

private extension View {
    func mark(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// Every scroll view of the screen, from top to bottom and then from the leading edge.
@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let found = descendants(view).compactMap { $0 as? UIScrollView }
    let placed = found.enumerated().map { entry in
        (entry.offset, entry.element, entry.element.convert(entry.element.bounds, to: nil))
    }
    return placed.sorted { a, b in
        (a.2.minY.rounded(), a.2.minX.rounded(), a.0) < (b.2.minY.rounded(), b.2.minX.rounded(), b.0)
    }.map { $0.1 }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted<Root: View>(_ root: Root, _ use: (UIWindow, UIView) -> Void) {
    let host = UIHostingController(rootView: root)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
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
    settle(window)
    use(window, host.view)
}

// Japanese sentences with Latin words and bold runs, whose lines end at different widths.
private struct Paragraphs: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("庭の**青い如雨露**は、火曜の朝に Basil と Thyme の鉢へ水を運び、縁側の隅で乾きます。")
            Text("苗札は 48 枚、Compost 袋は三つ。穂先（二割）は雨樋沿いへ、鋏と麻紐は木箱へ。")
            Text("green leaves and **red stems** sway, then 温室の**硝子戸**が夕風でかすかに鳴ります。")
        }
        .font(.custom("BIZUDGothic-Regular", fixedSize: 15))
    }
}

// The indicators are the subviews of the scroll view 3 points wide, in its own coordinates.
@MainActor
private func capture(_ r: Recorder, _ key: String, _ journal: Journal, _ view: UIView) {
    guard let scroll = scrollViews(view).first else {
        r.record(key + "Scroller", false)
        return
    }
    r.record(key + "Container", journal.frames["container"].map { numbers($0) }, as: .geometry)
    r.record(key + "Text", journal.frames["text"].map { numbers($0) }, as: .geometry)
    r.record(key + "ViewFrame", numbers(scroll.convert(scroll.bounds, to: nil)), as: .geometry)
    r.record(key + "Bounds", numbers(scroll.bounds), as: .geometry)
    r.record(key + "ContentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
    let marks = scroll.subviews.map { $0.frame }.filter { abs($0.width - 3) < 0.5 && $0.height >= 3 }
    r.record(key + "Indicator", marks.map { numbers($0) }, as: marks.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_ScrollContainers_wrapping_text_width_by_proposal(_ r: Recorder) {
    for width in [CGFloat(268), 297, 310, 323, 341] {
        let journal = Journal()
        mounted(ScrollView { Paragraphs().mark("text", journal) }
            .frame(maxHeight: 120)
            .frame(maxWidth: width)
            .mark("container", journal)
            .environment(\.locale, Locale(identifier: "ja_JP"))) { _, view in
            capture(r, "width\(Int(width))", journal, view)
        }
    }
}
