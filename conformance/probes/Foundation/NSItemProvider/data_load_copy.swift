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

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

func probe_Foundation_NSItemProvider_data_load_copy(_ r: Recorder) {
    let original = NSItemProvider()
    let calls = Observation<Bool>()
    let type = "com.example.first"
    original.registerDataRepresentation(forTypeIdentifier: type, visibility: .all) { done in
        calls.append(true)
        done(Data([65]), nil)
        return nil
    }
    original.registerDataRepresentation(forTypeIdentifier: "com.example.second", visibility: .all) { _ in nil }
    original.suggestedName = "source.dat"
    let p = original.copy() as! NSItemProvider
    r.record("same", p === original)
    r.record("name", p.suggestedName)
    r.record("identifiers", p.registeredTypeIdentifiers)
    let result = Observation<[String?]>()
    _ = p.loadDataRepresentation(forTypeIdentifier: type) { bytes, error in
        result.append([bytes.map { Array($0).map(String.init).joined(separator: ",") }] + errorFields(error))
    }
    _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: 0.25)
    r.record("result", result.read().first)
    r.record("original_handler_calls", calls.read().count)
}
