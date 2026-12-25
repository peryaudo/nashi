// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private final class Journal: @unchecked Sendable {
    var log: [String] = []
    var frames: [String: CGRect] = [:]
    var alive: Set<String> = []
    var seen: Set<String> = []

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

@Observable
private final class Model {
    var position = ScrollPosition(idType: Int.self)
    var ident: Int? = nil
    var ids: [Int] = Array(0..<60)
    var height: CGFloat? = nil
    var extra: CGFloat = 0
}

private enum Bind { case nothing, position, ident }

private struct Setup {
    var lazy = false
    var spacing: CGFloat = 0
    var layout = true
    var enabled = true
    var bind = Bind.position
    var anchor: UnitPoint? = nil
    var defaults: [(UnitPoint?, ScrollAnchorRole?)] = []
    var axes: Axis.Set = .vertical
    var tall: [Int: CGFloat] = [:]
    var geometry = false
    var phases = false
}

private func rounded(_ value: CGFloat) -> Double {
    (Double(value) * 1000).rounded() / 1000 + 0
}

private func numbers(_ rect: CGRect) -> [Double] {
    [rounded(rect.minX), rounded(rect.minY), rounded(rect.width), rounded(rect.height)]
}

private func describe(_ position: ScrollPosition) -> String {
    var parts: [String] = []
    let edge: String = position.edge.map { String(describing: $0) } ?? "nil"
    parts.append("edge=\(edge)")
    let point: String = position.point.map { "(\(rounded($0.x)),\(rounded($0.y)))" } ?? "nil"
    parts.append("point=\(point)")
    if #available(iOS 26.0, *) {
        let x: String = position.x.map { "\(rounded($0))" } ?? "nil"
        let y: String = position.y.map { "\(rounded($0))" } ?? "nil"
        parts.append("x=\(x)")
        parts.append("y=\(y)")
    }
    if let number = position.viewID(type: Int.self) {
        parts.append("viewID=\(number)")
    } else {
        parts.append(position.viewID == nil ? "viewID=nil" : "viewID=other")
    }
    parts.append("user=\(position.isPositionedByUser)")
    return parts.joined(separator: " ")
}

private func rowHeight(_ index: Int) -> CGFloat {
    let pattern: [CGFloat] = [44, 60, 36, 72, 52]
    return pattern[((index % pattern.count) + pattern.count) % pattern.count]
}

private struct Rows: View {
    let journal: Journal
    let model: Model
    let setup: Setup

    private func width(_ length: CGFloat) -> CGFloat? {
        if setup.axes == .horizontal { return length }
        if setup.axes == .vertical { return nil }
        return 900
    }

    var body: some View {
        ForEach(model.ids, id: \.self) { i in
            let length = setup.tall[i] ?? rowHeight(i) + model.extra
            (i % 2 == 0 ? Color.red : Color.blue)
                .frame(width: width(length), height: setup.axes == .horizontal ? 200 : length)
                .background { GeometryReader { geometry in journal.note("r\(i)", geometry.frame(in: .global)) } }
                .onAppear {
                    journal.alive.insert("r\(i)")
                    journal.seen.insert("r\(i)")
                }
                .onDisappear { journal.alive.remove("r\(i)") }
                .id(i)
        }
    }
}

private struct Stack: View {
    let journal: Journal
    let model: Model
    let setup: Setup

    var body: some View {
        if setup.axes == .horizontal {
            if setup.lazy {
                LazyHStack(spacing: setup.spacing) { Rows(journal: journal, model: model, setup: setup) }
            } else {
                HStack(spacing: setup.spacing) { Rows(journal: journal, model: model, setup: setup) }
            }
        } else if setup.lazy {
            LazyVStack(spacing: setup.spacing) { Rows(journal: journal, model: model, setup: setup) }
        } else {
            VStack(spacing: setup.spacing) { Rows(journal: journal, model: model, setup: setup) }
        }
    }
}

private struct Screen: View {
    let journal: Journal
    @Bindable var model: Model
    let setup: Setup

    var body: some View {
        var view = AnyView(ScrollView(setup.axes) {
            if setup.layout {
                Stack(journal: journal, model: model, setup: setup).scrollTargetLayout(isEnabled: setup.enabled)
            } else {
                Stack(journal: journal, model: model, setup: setup)
            }
        })
        switch setup.bind {
        case .nothing: break
        case .position: view = AnyView(view.scrollPosition($model.position, anchor: setup.anchor))
        case .ident: view = AnyView(view.scrollPosition(id: $model.ident, anchor: setup.anchor))
        }
        for (anchor, role) in setup.defaults {
            if let role {
                view = AnyView(view.defaultScrollAnchor(anchor, for: role))
            } else {
                view = AnyView(view.defaultScrollAnchor(anchor))
            }
        }
        if setup.geometry {
            view = AnyView(view.onScrollGeometryChange(for: [Double].self) { geometry in
                [rounded(geometry.contentOffset.x), rounded(geometry.contentOffset.y),
                 rounded(geometry.contentSize.height)]
            } action: { old, new in
                journal.log.append("geometry \(old) -> \(new)")
            })
        }
        if setup.phases {
            view = AnyView(view.onScrollPhaseChange { old, new, context in
                let offset = context.geometry.contentOffset
                let speed = context.velocity.map { "(\(rounded($0.dx)),\(rounded($0.dy)))" } ?? "nil"
                journal.log.append("phase \(old)>\(new) offset=(\(rounded(offset.x)),\(rounded(offset.y))) velocity=\(speed)")
            })
        }
        return view.frame(height: model.height)
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func scrollView(_ view: UIView) -> UIScrollView? {
    descendants(view).compactMap { $0 as? UIScrollView }.first
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.03)
    window.layoutIfNeeded()
}

// Shows the root in a window of its own and restores the previous key window and the animation setting.
@MainActor
private func mounted<Root: View>(_ root: Root, animated: Bool = false, _ use: (UIWindow, UIView) -> Void) {
    let host = UIHostingController(rootView: root)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(animated)
    defer {
        window.endEditing(true)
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

// The content offset of the first scroll view.
@MainActor
private func offset(_ view: UIView) -> [Double] {
    guard let scroll = scrollView(view) else { return [] }
    return [rounded(scroll.contentOffset.x), rounded(scroll.contentOffset.y)]
}

@MainActor
private func recordOffset(_ r: Recorder, _ key: String, _ view: UIView) {
    let value = offset(view)
    r.record(key, value, as: value.isEmpty ? .value : .geometry)
}

@MainActor
private func recordExtent(_ r: Recorder, _ key: String, _ view: UIView) {
    guard let scroll = scrollView(view) else {
        r.record(key, "no scroll view")
        return
    }
    let inset = scroll.adjustedContentInset
    r.record(key, [rounded(scroll.contentSize.width), rounded(scroll.contentSize.height),
                   rounded(scroll.bounds.width), rounded(scroll.bounds.height),
                   rounded(inset.top), rounded(inset.left), rounded(inset.bottom), rounded(inset.right)], as: .geometry)
}

// Moves the first scroll view to a distance from its resting offset.
@MainActor
private func slide(_ window: UIWindow, _ view: UIView, x: CGFloat = 0, y: CGFloat = 0) {
    guard let scroll = scrollView(view) else { return }
    let inset = scroll.adjustedContentInset
    scroll.setContentOffset(CGPoint(x: x - inset.left, y: y - inset.top), animated: false)
    settle(window)
}

@MainActor
func probe_SwiftUI_ScrollPosition_rows_appended_from_last_row_appearance(_ r: Recorder) {
    for (name, bound) in [("bound", true), ("loose", false)] {
        let journal = Journal()
        let model = Model()
        model.ids = Array(0..<20)
        struct Growing: View {
            let journal: Journal
            @Bindable var model: Model
            let bound: Bool
            var body: some View {
                let scroll = ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(model.ids, id: \.self) { i in
                            Color.red.frame(height: i % 2 == 0 ? 90 : 66)
                                .onAppear {
                                    if i == model.ids.last && model.ids.count < 40 {
                                        journal.log.append("append after \(i)")
                                        model.ids += Array((i + 1)...(i + 10))
                                    }
                                }
                                .id(i)
                        }
                    }
                    .scrollTargetLayout()
                }
                .onScrollGeometryChange(for: Double.self) { rounded($0.contentOffset.y) } action: { old, new in
                    journal.log.append("offset \(old) -> \(new)")
                }
                if bound {
                    scroll.scrollPosition($model.position)
                } else {
                    scroll
                }
            }
        }
        mounted(Growing(journal: journal, model: model, bound: bound)) { window, view in
            r.record(name + "Start", [journal.log.joined(separator: "; "), "\(model.ids.count)"])
            for step in 0..<3 {
                journal.log = []
                if bound {
                    model.position.scrollTo(edge: .bottom)
                    settle(window)
                } else {
                    slide(window, view, y: CGFloat(900 + step * 800))
                }
                settle(window)
                r.record("\(name)\(step)", journal.log)
                r.record("\(name)Count\(step)", model.ids.count)
                recordOffset(r, "\(name)Offset\(step)", view)
            }
        }
    }
    do {
        struct Feed: View {
            let journal: Journal
            @Bindable var model: Model
            var body: some View {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(model.ids, id: \.self) { i in
                            Color.blue.frame(height: 80)
                                .onAppear {
                                    if i == model.ids.last && model.ids.count < 40 {
                                        journal.log.append("append after \(i)")
                                        model.ids += Array((i + 1)...(i + 10))
                                    }
                                }
                                .id(i)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollPosition(id: $model.ident)
            }
        }
        let journal = Journal()
        let model = Model()
        model.ids = Array(0..<20)
        mounted(Feed(journal: journal, model: model)) { window, view in
            for target in [19, 29] {
                journal.log = []
                model.ident = target
                settle(window)
                settle(window)
                r.record("idLog\(target)", journal.log)
                r.record("idCount\(target)", model.ids.count)
                r.record("idShown\(target)", model.ident ?? -1)
                recordOffset(r, "idOffset\(target)", view)
            }
        }
    }
}
