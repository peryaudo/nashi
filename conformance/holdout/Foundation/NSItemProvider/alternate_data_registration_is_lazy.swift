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

func probe_Foundation_NSItemProvider_alternate_data_registration_is_lazy(_ r: Recorder) {
    let p = NSItemProvider()
    let calls = Observation<Bool>()
    p.registerDataRepresentation(forTypeIdentifier: "public.text", visibility: .all) { done in
        calls.append(true)
        done(Data([90]), nil)
        return nil
    }
    r.record("called", !calls.read().isEmpty)
}
