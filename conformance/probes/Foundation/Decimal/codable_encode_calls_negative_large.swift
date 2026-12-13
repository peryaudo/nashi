// SPDX-License-Identifier: Apache-2.0
// The calls encode(to:) makes for a negative value of many digits (U10).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private final class Log { var lines: [String] = [] }

private struct Key: CodingKey {
    var stringValue: String
    var intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { self.stringValue = String(intValue); self.intValue = intValue }
}

private struct LogEncoder: Encoder {
    let log: Log
    var codingPath: [any CodingKey] { [] }
    var userInfo: [CodingUserInfoKey: Any] { [:] }
    func container<K: CodingKey>(keyedBy type: K.Type) -> KeyedEncodingContainer<K> {
        log.lines.append("keyed")
        return KeyedEncodingContainer(Keyed<K>(log: log))
    }
    func unkeyedContainer() -> any UnkeyedEncodingContainer {
        log.lines.append("unkeyed")
        return Unkeyed(log: log)
    }
    func singleValueContainer() -> any SingleValueEncodingContainer {
        log.lines.append("single")
        return Single(log: log)
    }
}

private func name(_ k: any CodingKey) -> String { k.stringValue + "/" + (k.intValue.map { String($0) } ?? "nil") }

private func note<T: Encodable>(_ log: Log, _ prefix: String, _ value: T) throws {
    if value is String || value is Bool || value is any BinaryInteger || value is Double || value is Float {
        log.lines.append(prefix + " " + String(describing: T.self) + " " + String(describing: value))
    } else {
        log.lines.append(prefix + " nested " + String(describing: T.self))
        try value.encode(to: LogEncoder(log: log))
    }
}

private struct Keyed<K: CodingKey>: KeyedEncodingContainerProtocol {
    let log: Log
    var codingPath: [any CodingKey] { [] }
    mutating func encodeNil(forKey key: K) throws { log.lines.append(name(key) + " nil") }
    mutating func encode<T: Encodable>(_ value: T, forKey key: K) throws { try note(log, name(key), value) }
    mutating func nestedContainer<N: CodingKey>(keyedBy keyType: N.Type, forKey key: K) -> KeyedEncodingContainer<N> {
        log.lines.append(name(key) + " keyed")
        return KeyedEncodingContainer(Keyed<N>(log: log))
    }
    mutating func nestedUnkeyedContainer(forKey key: K) -> any UnkeyedEncodingContainer {
        log.lines.append(name(key) + " unkeyed")
        return Unkeyed(log: log)
    }
    mutating func superEncoder() -> any Encoder { LogEncoder(log: log) }
    mutating func superEncoder(forKey key: K) -> any Encoder { LogEncoder(log: log) }
}

private struct Unkeyed: UnkeyedEncodingContainer {
    let log: Log
    var codingPath: [any CodingKey] { [] }
    var count: Int = 0
    mutating func encodeNil() throws { log.lines.append("element nil"); count += 1 }
    mutating func encode<T: Encodable>(_ value: T) throws { try note(log, "element", value); count += 1 }
    mutating func nestedContainer<N: CodingKey>(keyedBy keyType: N.Type) -> KeyedEncodingContainer<N> {
        log.lines.append("element keyed")
        return KeyedEncodingContainer(Keyed<N>(log: log))
    }
    mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
        log.lines.append("element unkeyed")
        return Unkeyed(log: log)
    }
    mutating func superEncoder() -> any Encoder { LogEncoder(log: log) }
}

private struct Single: SingleValueEncodingContainer {
    let log: Log
    var codingPath: [any CodingKey] { [] }
    mutating func encodeNil() throws { log.lines.append("value nil") }
    mutating func encode<T: Encodable>(_ value: T) throws { try note(log, "value", value) }
}

func probe_Foundation_Decimal_codable_encode_calls_negative_large(_ r: Recorder) {
    let log = Log()
    let value: Decimal = dec("-123456789012345678901234567890")
    do {
        try value.encode(to: LogEncoder(log: log))
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
    r.record("calls", log.lines)
}
