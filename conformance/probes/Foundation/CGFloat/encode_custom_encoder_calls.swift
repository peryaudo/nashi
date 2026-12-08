// SPDX-License-Identifier: Apache-2.0
// Which container kind and primitive CGFloat.encode(to:) writes to an encoder of its own.
import Foundation
import ProbeKit

private final class Log { var calls: [String] = [] }

private struct Single: SingleValueEncodingContainer {
    let log: Log
    var codingPath: [CodingKey] { [] }
    func encodeNil() throws { log.calls.append("nil") }
    func encode(_ value: Bool) throws { log.calls.append("Bool") }
    func encode(_ value: String) throws { log.calls.append("String") }
    func encode(_ value: Double) throws { log.calls.append("Double:" + String(value)) }
    func encode(_ value: Float) throws { log.calls.append("Float:" + String(value)) }
    func encode(_ value: Int) throws { log.calls.append("Int") }
    func encode(_ value: Int8) throws { log.calls.append("Int8") }
    func encode(_ value: Int16) throws { log.calls.append("Int16") }
    func encode(_ value: Int32) throws { log.calls.append("Int32") }
    func encode(_ value: Int64) throws { log.calls.append("Int64") }
    func encode(_ value: UInt) throws { log.calls.append("UInt") }
    func encode(_ value: UInt8) throws { log.calls.append("UInt8") }
    func encode(_ value: UInt16) throws { log.calls.append("UInt16") }
    func encode(_ value: UInt32) throws { log.calls.append("UInt32") }
    func encode(_ value: UInt64) throws { log.calls.append("UInt64") }
    func encode<T: Encodable>(_ value: T) throws { log.calls.append("Encodable") }
}

private struct Recording: Encoder {
    let log: Log
    var codingPath: [CodingKey] { [] }
    var userInfo: [CodingUserInfoKey: Any] { [:] }
    func container<Key: CodingKey>(keyedBy type: Key.Type) -> KeyedEncodingContainer<Key> {
        log.calls.append("keyedContainer")
        return KeyedEncodingContainer(Keyed<Key>(log: log))
    }
    func unkeyedContainer() -> UnkeyedEncodingContainer {
        log.calls.append("unkeyedContainer")
        return Unkeyed(log: log)
    }
    func singleValueContainer() -> SingleValueEncodingContainer {
        log.calls.append("singleValueContainer")
        return Single(log: log)
    }
}

private struct Keyed<Key: CodingKey>: KeyedEncodingContainerProtocol {
    let log: Log
    var codingPath: [CodingKey] { [] }
    func encodeNil(forKey key: Key) throws { log.calls.append("keyed.nil") }
    func encode<T: Encodable>(_ value: T, forKey key: Key) throws { log.calls.append("keyed.encode") }
    func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type, forKey key: Key) -> KeyedEncodingContainer<NestedKey> {
        KeyedEncodingContainer(Keyed<NestedKey>(log: log))
    }
    func nestedUnkeyedContainer(forKey key: Key) -> UnkeyedEncodingContainer { Unkeyed(log: log) }
    func superEncoder() -> Encoder { Recording(log: log) }
    func superEncoder(forKey key: Key) -> Encoder { Recording(log: log) }
}

private struct Unkeyed: UnkeyedEncodingContainer {
    let log: Log
    var codingPath: [CodingKey] { [] }
    var count: Int { 0 }
    func encodeNil() throws { log.calls.append("unkeyed.nil") }
    func encode<T: Encodable>(_ value: T) throws { log.calls.append("unkeyed.encode") }
    func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type) -> KeyedEncodingContainer<NestedKey> {
        KeyedEncodingContainer(Keyed<NestedKey>(log: log))
    }
    func nestedUnkeyedContainer() -> UnkeyedEncodingContainer { Unkeyed(log: log) }
    func superEncoder() -> Encoder { Recording(log: log) }
}

private func calls(_ value: CGFloat) -> [String] {
    let log = Log()
    do { try value.encode(to: Recording(log: log)) } catch { log.calls.append("threw") }
    return log.calls
}

func probe_Foundation_CGFloat_encode_custom_encoder_calls(_ r: Recorder) {
    r.record("tenth", calls(0.1))
    r.record("integral", calls(3))
    r.record("negativeZero", calls(-0.0))
    r.record("infinity", calls(CGFloat.infinity))
    r.record("beyondFloat", calls(16777217))
}
