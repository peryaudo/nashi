// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Run {
    let date: Date
    let cadence: String
    let at: Date
}

private final class Journal: @unchecked Sendable {
    private let lock = ProbeLock()
    private var runs: [String: [Run]] = [:]
    var events: [String] = []
    var frames: [String: CGRect] = [:]
    var write: ((Int) -> Void)?
    func note(_ key: String, _ date: Date, _ cadence: String) -> Color {
        lock.lock()
        runs[key, default: []].append(Run(date: date, cadence: cadence, at: Date()))
        lock.unlock()
        return Color.clear
    }
    func place(_ key: String, _ frame: CGRect) -> Color {
        frames[key] = frame
        return Color.clear
    }
    func all(_ key: String = "a") -> [Run] {
        lock.lock()
        defer { lock.unlock() }
        return runs[key] ?? []
    }
    func dates(_ key: String = "a") -> [Date] {
        var result: [Date] = []
        for run in all(key) where result.last != run.date { result.append(run.date) }
        return result
    }
    func cadences(_ key: String) -> [String] {
        var result: [String] = []
        for run in all(key) where result.last != run.cadence { result.append(run.cadence) }
        return result
    }
}

@MainActor
private func mount<V: View>(_ root: V) -> (UIWindow, UIHostingController<V>) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return (window, host)
}

@MainActor
private func unmount(_ window: UIWindow) {
    window.isHidden = true
    window.rootViewController = nil
    ProbeRunLoop.turn(3)
}

@MainActor
private func warmUp() {
    let (window, _) = mount(Text("warm"))
    ProbeRunLoop.run(for: 0.05)
    unmount(window)
}

/// The offset from `base` in seconds when the date is one of the scheduled ones, else whether it is
/// the time of the probe's own run.
private func tag(_ date: Date, _ base: Date, _ known: [Double]) -> String {
    let offset = date.timeIntervalSince(base)
    for value in known where abs(offset - value) < 0.0001 { return "\(value)" }
    return abs(offset) < 0.3 ? "current" : "other"
}

private struct Spot: View {
    let journal: Journal
    let key: String
    var body: some View {
        GeometryReader { proxy in
            journal.place(key, proxy.frame(in: .global))
        }
    }
}

@MainActor
func probe_SwiftUI_TimelineView_view_size_and_arrangement(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let single = UIHostingController(rootView: TimelineView(.everyMinute) { _ in
        Color.red.frame(width: 40, height: 20)
    })
    r.record("fixed content size", single.sizeThatFits(in: CGSize(width: 300, height: 200)), as: .geometry)
    let flexible = UIHostingController(rootView: TimelineView(.everyMinute) { _ in Color.red })
    r.record("flexible content size", flexible.sizeThatFits(in: CGSize(width: 300, height: 200)), as: .geometry)
    let (window, _) = mount(TimelineView(.everyMinute) { _ in
        Color.red.frame(width: 40, height: 20).background(Spot(journal: journal, key: "first"))
        Color(UIColor.blue).frame(width: 30, height: 10).background(Spot(journal: journal, key: "second"))
    }
    .background(Spot(journal: journal, key: "timeline"))
    .frame(width: 200, height: 100)
    .background(Spot(journal: journal, key: "box")))
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.1)
    let origin = journal.frames["box"]?.origin ?? .zero
    for key in ["timeline", "first", "second"] {
        r.record(key, journal.frames[key].map { $0.offsetBy(dx: -origin.x, dy: -origin.y) }, as: .geometry)
    }
    let (stacked, _) = mount(HStack {
        TimelineView(.everyMinute) { _ in
            Color.red.frame(width: 40, height: 20).background(Spot(journal: journal, key: "first in stack"))
            Color(UIColor.blue).frame(width: 30, height: 10).background(Spot(journal: journal, key: "second in stack"))
        }
    })
    defer { unmount(stacked) }
    ProbeRunLoop.run(for: 0.1)
    for key in ["first in stack", "second in stack"] {
        r.record(key, journal.frames[key], as: .geometry)
    }
}
