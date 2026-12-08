// SPDX-License-Identifier: Apache-2.0
// Which primitive CGFloat.init(from:) asks a single-value container for, and what it does when refused.
import Foundation
import ProbeKit

private final class Log { var calls: [String] = [] }

private struct Container: SingleValueDecodingContainer {
    let log: Log
    let refuse: Set<String>
    var codingPath: [CodingKey] { [] }
    func fetch<T>(_ name: String, _ value: T) throws -> T {
        log.calls.append(name)
        if refuse.contains(name) {
            throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: [], debugDescription: "refused " + name))
        }
        return value
    }
    func decodeNil() -> Bool { log.calls.append("nil"); return false }
    func decode(_ type: Bool.Type) throws -> Bool { try fetch("Bool", true) }
    func decode(_ type: String.Type) throws -> String { try fetch("String", "") }
    func decode(_ type: Double.Type) throws -> Double { try fetch("Double", 0.1) }
    func decode(_ type: Float.Type) throws -> Float { try fetch("Float", 0.5) }
    func decode(_ type: Int.Type) throws -> Int { try fetch("Int", 1) }
    func decode(_ type: Int8.Type) throws -> Int8 { try fetch("Int8", 1) }
    func decode(_ type: Int16.Type) throws -> Int16 { try fetch("Int16", 1) }
    func decode(_ type: Int32.Type) throws -> Int32 { try fetch("Int32", 1) }
    func decode(_ type: Int64.Type) throws -> Int64 { try fetch("Int64", 1) }
    func decode(_ type: UInt.Type) throws -> UInt { try fetch("UInt", 1) }
    func decode(_ type: UInt8.Type) throws -> UInt8 { try fetch("UInt8", 1) }
    func decode(_ type: UInt16.Type) throws -> UInt16 { try fetch("UInt16", 1) }
    func decode(_ type: UInt32.Type) throws -> UInt32 { try fetch("UInt32", 1) }
    func decode(_ type: UInt64.Type) throws -> UInt64 { try fetch("UInt64", 1) }
    func decode<T: Decodable>(_ type: T.Type) throws -> T { try fetch("Decodable", try T(from: DummyDecoder(log: log, refuse: refuse))) }
}

private struct DummyDecoder: Decoder {
    let log: Log
    let refuse: Set<String>
    var codingPath: [CodingKey] { [] }
    var userInfo: [CodingUserInfoKey: Any] { [:] }
    func container<Key: CodingKey>(keyedBy type: Key.Type) throws -> KeyedDecodingContainer<Key> {
        throw DecodingError.typeMismatch(type, DecodingError.Context(codingPath: [], debugDescription: "keyed"))
    }
    func unkeyedContainer() throws -> UnkeyedDecodingContainer {
        throw DecodingError.typeMismatch(Any.self, DecodingError.Context(codingPath: [], debugDescription: "unkeyed"))
    }
    func singleValueContainer() throws -> SingleValueDecodingContainer {
        log.calls.append("singleValueContainer")
        return Container(log: log, refuse: refuse)
    }
}

private func run(_ r: Recorder, _ refuse: Set<String>) {
    let log = Log()
    var bits: UInt? = nil
    var kind = "none"
    do {
        bits = try CGFloat(from: DummyDecoder(log: log, refuse: refuse)).bitPattern
    } catch let e as DecodingError {
        if case .typeMismatch(_, let c) = e { kind = "typeMismatch:" + c.debugDescription } else { kind = "otherDecodingError" }
    } catch {
        kind = "other"
    }
    r.record("calls", log.calls)
    r.record("value", bits.map { String(Double(bitPattern: UInt64($0))) })
    r.record("error", kind)
}

func probe_Foundation_CGFloat_decode_custom_decoder_refuses_double(_ r: Recorder) {
    run(r, ["Double"])
}
