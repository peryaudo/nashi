// SPDX-License-Identifier: Apache-2.0
// Unspecified (U44): the keyed calls encode(with:) makes on a coder that allows keyed coding.
import Foundation
import ProbeKit

final class IndexPathKeyedCallLog: NSCoder {
    var calls: [String] = []
    override var allowsKeyedCoding: Bool { true }
    override func version(forClassName className: String) -> Int { 0 }

    private func hex(_ bytes: [UInt8]) -> String {
        bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined(separator: " ")
    }
    private func describe(_ object: Any?) -> String {
        guard let object else { return "nil" }
        if let data = object as? Data { return "data " + hex([UInt8](data)) }
        return "object"
    }

    override func encode(_ object: Any?, forKey key: String) { calls.append("object \(key): " + describe(object)) }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { calls.append("conditional \(key): " + describe(object)) }
    override func encode(_ value: Bool, forKey key: String) { calls.append("bool \(key): \(value)") }
#if canImport(ObjectiveC)
    override func encodeCInt(_ value: Int32, forKey key: String) { calls.append("cint \(key): \(value)") }
#endif
    override func encode(_ value: Int32, forKey key: String) { calls.append("int32 \(key): \(value)") }
    override func encode(_ value: Int64, forKey key: String) { calls.append("int64 \(key): \(value)") }
    override func encode(_ value: Int, forKey key: String) { calls.append("integer \(key): \(value)") }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        calls.append("bytes \(key): " + hex([UInt8](UnsafeBufferPointer(start: bytes, count: bytes == nil ? 0 : length))))
    }
}

func probe_Foundation_IndexPath_ns_coder_keyed_calls(_ r: Recorder) {
    for (label, values) in [("empty", [Int]()), ("one", [5]), ("two", [1, 2]), ("large", [-1, 8192, 3])] {
        let coder = IndexPathKeyedCallLog()
        NSIndexPath(indexes: values, length: values.count).encode(with: coder)
        r.record(label, coder.calls)
    }
}
