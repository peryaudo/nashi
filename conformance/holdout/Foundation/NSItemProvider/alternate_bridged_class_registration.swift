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

func probe_Foundation_NSItemProvider_alternate_bridged_class_registration(_ r: Recorder) {
    let p = NSItemProvider()
    let calls = Observation<Bool>()
    p.registerObject(ofClass: String.self, visibility: .all) { done in
        calls.append(true)
        done("alternate", nil)
        return nil
    }
    r.record("identifiers", p.registeredTypeIdentifiers)
    r.record("called", !calls.read().isEmpty)
}
