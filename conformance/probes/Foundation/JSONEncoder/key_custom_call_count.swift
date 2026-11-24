// SPDX-License-Identifier: Apache-2.0
// The page says the closure runs once for each key; this counts the calls for three keys.
import Foundation
import ProbeKit

private struct AnyKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init(_ string: String, _ int: Int? = nil) {
        stringValue = string
        intValue = int
    }
    init?(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { self.init(String(intValue), intValue) }
}

private struct Fields: Encodable {
    var names: [String]
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        for (i, n) in names.enumerated() { try c.encode(i, forKey: AnyKey(n)) }
    }
}

private final class Counter: @unchecked Sendable {
    private let lock = NSLock()
    private var n = 0
    func bump() {
        lock.lock()
        n += 1
        lock.unlock()
    }
    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return n
    }
}

func probe_Foundation_JSONEncoder_key_custom_call_count(_ r: Recorder) {
    let counter = Counter()
    let e = JSONEncoder()
    e.keyEncodingStrategy = .custom { path in
        counter.bump()
        return path.last!
    }
    let d = try? e.encode(Fields(names: ["a", "b", "c"]))
    r.record("encoded", d != nil)
    r.record("calls", counter.value)
}
