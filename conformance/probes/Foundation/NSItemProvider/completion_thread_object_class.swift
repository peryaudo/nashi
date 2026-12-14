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

func probe_Foundation_NSItemProvider_completion_thread_object_class(_ r: Recorder) {
    let p = NSItemProvider(object: "x" as NSString)
    let callbacks = Observation<Bool>()
    _ = p.loadObject(ofClass: NSString.self) { (_: (any NSItemProviderReading)?, _: (any Error)?) in
        callbacks.append(Thread.isMainThread)
    }
    let immediate = callbacks.read()
    let blocked = callbacks.wait()
    _ = ProbeRunLoop.run(until: { !callbacks.read().isEmpty }, timeout: 0.25)
    r.record("on_main", callbacks.read().first)
    r.record("inline_on_main", immediate.first == true)
    r.record("completed_by_end_of_blocking_wait", !blocked.isEmpty)
}
