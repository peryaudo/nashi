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
    var pulls = 0
    var frames: [String: CGRect] = [:]
    var write: ((Int) -> Void)?
    func note(_ key: String, _ date: Date, _ cadence: String) -> Color {
        lock.lock()
        runs[key, default: []].append(Run(date: date, cadence: cadence, at: Date()))
        lock.unlock()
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

private struct Counted: TimelineSchedule {
    let journal: Journal
    let step: Double
    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnySequence<Date> {
        journal.events.append("entries \(mode == .normal ? "normal" : "low") "
            + (abs(Date().timeIntervalSince(startDate)) < 0.3 ? "current" : "other"))
        let step = step
        let journal = journal
        return AnySequence { () -> AnyIterator<Date> in
            var index = 0
            return AnyIterator {
                journal.pulls += 1
                defer { index += 1 }
                return startDate.addingTimeInterval(Double(index) * step)
            }
        }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var value = 0
    var body: some View {
        journal.write = { value = $0 }
        return VStack {
            Text("\(value)")
            if value != 1 {
                TimelineView(Counted(journal: journal, step: value == 3 ? 0.25 : 0.1)) { context in
                    journal.note("a", context.date, "\(context.cadence)")
                }
            }
        }
    }
}

/// Built outside the main actor: the content closure must not be isolated to it, since SwiftUI may
/// call it from another thread.
private func row(_ journal: Journal, _ start: Date) -> TimelineView<PeriodicTimelineSchedule, Color> {
    TimelineView(.periodic(from: start, by: 0.05)) { (context: TimelineViewDefaultContext) in
        journal.note("a", context.date, "\(context.cadence)")
    }
}

private struct ListRoot: View {
    let journal: Journal
    let start: Date
    var body: some View {
        List {
            row(journal, start).frame(height: 60)
            ForEach(0..<80, id: \.self) { index in
                Text("row \(index)").frame(height: 60)
            }
        }
    }
}

@MainActor
private func firstScrollView(_ view: UIView) -> UIScrollView? {
    if let scroll = view as? UIScrollView { return scroll }
    for child in view.subviews {
        if let found = firstScrollView(child) { return found }
    }
    return nil
}

@MainActor
func probe_SwiftUI_TimelineView_reinserted_view_asks_again(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let (window, _) = mount(Root(journal: journal))
    defer { unmount(window) }
    ProbeRunLoop.run(for: 0.15)
    journal.write?(1)
    ProbeRunLoop.run(for: 0.15)
    let runs = journal.all().count
    let back = Date()
    journal.write?(2)
    ProbeRunLoop.run(for: 0.1)
    r.record("calls", journal.events)
    r.record("first date is new", journal.all().dropFirst(runs).first.map { $0.date >= back.addingTimeInterval(-0.05) })
    unmount(window)

    // A view that leaves the screen by scrolling.
    let listed = Journal()
    let (list, host) = mount(ListRoot(journal: listed, start: Date()))
    defer { unmount(list) }
    ProbeRunLoop.run(for: 0.12)
    r.record("row ticked while shown", listed.dates().count >= 2)
    let scroll = firstScrollView(host.view)
    r.record("list has a scroll view", scroll != nil)
    guard let scroll else { return }
    let top = scroll.contentOffset
    scroll.setContentOffset(CGPoint(x: top.x, y: top.y + 2000), animated: false)
    ProbeRunLoop.run(for: 0.1)
    let away = listed.dates().count
    ProbeRunLoop.run(for: 0.15)
    r.record("row advanced while scrolled away", listed.dates().count > away)
    let returned = Date()
    scroll.setContentOffset(top, animated: false)
    ProbeRunLoop.run(for: 0.1)
    r.record("row date on return is current", listed.dates().last.map { $0 >= returned.addingTimeInterval(-0.06) })
}
