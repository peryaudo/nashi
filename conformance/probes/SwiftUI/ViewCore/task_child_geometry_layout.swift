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

@MainActor
private final class Journal {
    var counts: [String: Int] = [:]
    var values: [String: Int] = [:]
    var frames: [String: [Double]] = [:]
    var task: Task<Void, Never>?
    weak var window: UIWindow?
    var completed = false
    var taskCounts: [String: [String: Int]] = [:]
    var taskValues: [String: [String: Int]] = [:]
    var taskFrames: [String: [String: [Double]]] = [:]

    func note(_ name: String, _ value: Int) {
        counts[name, default: 0] += 1
        values[name] = value
    }

    func capture(_ phase: String) {
        taskCounts[phase] = counts
        taskValues[phase] = values
        taskFrames[phase] = frames
    }
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [
                name: [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            ])
        }
    }
}

private struct Sibling: View {
    let name: String
    let journal: Journal
    var body: some View {
        journal.note(name, 0)
        return Marker(name: name)
    }
}

private struct Child: View {
    let journal: Journal
    @State private var value = 2

    var body: some View {
        journal.note("child", value)
        if journal.task == nil {
            journal.task = Task { @MainActor in
                guard !Task.isCancelled else { return }
                journal.capture("beforeWrite")
                value = 19
                journal.capture("afterWrite")
                journal.window?.layoutIfNeeded()
                journal.capture("afterLayout")
                journal.completed = true
            }
        }
        return Group {
            Marker(name: "child:" + String(value))
            if value == 19 {
                Marker(name: "additional")
            }
        }
    }
}

private struct Root: View {
    let journal: Journal
    var body: some View {
        journal.note("root", 0)
        return Group {
            Sibling(name: "before", journal: journal)
            GeometryReader { proxy in
                let _ = journal.note("geometry", Int(proxy.size.height))
                Child(journal: journal)
            }
            Sibling(name: "after", journal: journal)
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_task_child_geometry_layout(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal).onPreferenceChange(Frames.self) {
        journal.frames = $0
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    journal.window = window
    defer {
        journal.task?.cancel()
        journal.task = nil
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    r.record("layoutCounts", journal.counts)
    r.record("layoutValues", journal.values)
    r.record("layoutFrames", journal.frames)
    r.snapshotCurrent("layoutTree", host.view)
    let completed = ProbeRunLoop.run(until: { journal.completed }, timeout: 0.3)
    r.record("completed", completed)
    r.record("taskCounts", journal.taskCounts)
    r.record("taskValues", journal.taskValues)
    r.record("taskFrames", journal.taskFrames)
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("updatedCounts", journal.counts)
    r.record("updatedValues", journal.values)
    r.record("updatedFrames", journal.frames)
    r.snapshotCurrent("updatedTree", host.view)
    ProbeRunLoop.run(for: 0.025)
    r.record("lateCounts", journal.counts)
}
