// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: data the closure itself encodes.
// Only the first call encodes the data again, so that the calls end.
import Foundation
import ProbeKit

private struct OwnError: Error {}

private final class Counter: @unchecked Sendable {
    private let lock = NSLock()
    private var n = 0
    func bump() -> Int {
        lock.lock()
        defer { lock.unlock() }
        n += 1
        return n
    }
    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return n
    }
}

private func note(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var json: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        json = String(data: try body(), encoding: .utf8)
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            path = context.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch is OwnError {
        kind = "own"
    } catch {
        kind = "other"
    }
    r.record(prefix + "json", json)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

func probe_Foundation_JSONEncoder_data_custom_nested_data(_ r: Recorder) {
    let counter = Counter()
    let e = JSONEncoder()
    e.dataEncodingStrategy = .custom { data, encoder in
        if counter.bump() == 1 {
            var c = encoder.unkeyedContainer()
            try c.encode("wrapped")
            try c.encode(data)
        } else {
            var c = encoder.singleValueContainer()
            try c.encode("again")
        }
    }
    note(r) { try e.encode([Data([1, 2])]) }
    r.record("calls", counter.value)
}
