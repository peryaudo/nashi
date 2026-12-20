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
    var taskValues: [Int] = []
    var completed = false

    func note(_ name: String, _ value: Int) {
        counts[name, default: 0] += 1
        values[name] = value
    }

    func launch(state: State<Int>, binding: Binding<Int>) {
        guard task == nil else { return }
        task = Task { @MainActor in
            guard !Task.isCancelled else { return }
            taskValues = [state.wrappedValue, binding.wrappedValue]
            state.wrappedValue = 7
            taskValues.append(state.wrappedValue)
            taskValues.append(binding.wrappedValue)
            binding.wrappedValue = 19
            taskValues.append(state.wrappedValue)
            taskValues.append(binding.wrappedValue)
            completed = true
        }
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

private struct Property: DynamicProperty {
    @State var value = 2
    let note: (Int, State<Int>, Binding<Int>) -> Void

    mutating func update() {
        note(value, _value, $value)
    }
}

private struct Root: View {
    let journal: Journal
    private var property: Property

    init(journal: Journal) {
        self.journal = journal
        property = Property(note: { value, state, binding in
            journal.note("update", value)
            journal.launch(state: state, binding: binding)
        })
    }

    var body: some View {
        journal.note("body", property.value)
        return Marker(name: String(property.value))
    }
}

@MainActor
func probe_SwiftUI_ViewCore_task_from_dynamic_property(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal).onPreferenceChange(Frames.self) {
        journal.frames = $0
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        journal.task?.cancel()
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
    r.record("taskValues", journal.taskValues)
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("updatedCounts", journal.counts)
    r.record("updatedValues", journal.values)
    r.record("updatedFrames", journal.frames)
    r.snapshotCurrent("updatedTree", host.view)
    ProbeRunLoop.run(for: 0.025)
    r.record("lateCounts", journal.counts)
}
