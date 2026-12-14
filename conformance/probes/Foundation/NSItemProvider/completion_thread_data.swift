// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observation<Value: Sendable>: @unchecked Sendable {
    private let condition = NSCondition()
    private var values: [Value] = []

    func append(_ value: Value) {
        condition.lock()
        values.append(value)
        condition.signal()
        condition.unlock()
    }

    func read() -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        return values
    }

    func wait(for count: Int = 1, seconds: Double = 0.25) -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        let deadline = Date(timeIntervalSinceNow: seconds)
        while values.count < count && condition.wait(until: deadline) {}
        return values
    }
}

func probe_Foundation_NSItemProvider_completion_thread_data(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { done in
        done(Data([65]), nil)
        return nil
    }
    let callbacks = Observation<Bool>()
    _ = p.loadDataRepresentation(forTypeIdentifier: "public.utf8-plain-text") { _, _ in
        callbacks.append(Thread.isMainThread)
    }
    let immediate = callbacks.read()
    let blocked = callbacks.wait()
    _ = ProbeRunLoop.run(until: { !callbacks.read().isEmpty }, timeout: 0.25)
    r.record("on_main", callbacks.read().first)
    r.record("inline_on_main", immediate.first == true)
    r.record("completed_by_end_of_blocking_wait", !blocked.isEmpty)
}
