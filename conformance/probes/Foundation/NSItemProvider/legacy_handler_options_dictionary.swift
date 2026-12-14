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

func probe_Foundation_NSItemProvider_legacy_handler_options_dictionary(_ r: Recorder) {
    let p = NSItemProvider()
    let result = Observation<[String?]>()
    p.registerItem(forTypeIdentifier: "public.plain-text") { done, expected, options in
        result.append([expected.map { String(describing: $0) }, options.map { String($0.count) }, (options?["k"] as? Int).map(String.init)])
        done?("probe" as NSString, nil)
    }
    p.loadItem(forTypeIdentifier: "public.plain-text", options: ["k": 1]) { _, _ in }
    _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: 0.25)
    r.record("arguments", result.read().first)
}
