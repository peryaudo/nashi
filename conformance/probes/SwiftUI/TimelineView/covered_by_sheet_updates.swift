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

private struct Root: View {
    let journal: Journal
    @State private var value = 0
    @State private var start = Date()
    var body: some View {
        journal.write = { value = $0 }
        return TimelineView(.periodic(from: start, by: 0.1)) { context in
            journal.note("a", context.date, "\(context.cadence)")
        }
        .sheet(isPresented: Binding(get: { value == 1 }, set: { value = $0 ? 1 : 0 })) { Color(UIColor.blue) }
    }
}

@MainActor
func probe_SwiftUI_TimelineView_covered_by_sheet_updates(_ r: Recorder) {
    warmUp()
    let journal = Journal()
    let (window, host) = mount(Root(journal: journal))
    defer {
        host.dismiss(animated: false)
        ProbeRunLoop.run(for: 0.05)
        unmount(window)
    }
    ProbeRunLoop.run(for: 0.1)
    journal.write?(1)
    ProbeRunLoop.run(for: 0.45)
    r.record("sheet presented", host.presentedViewController != nil)
    let count = journal.dates().count
    ProbeRunLoop.run(for: 0.2)
    r.record("advanced while covered", journal.dates().count > count)
}
