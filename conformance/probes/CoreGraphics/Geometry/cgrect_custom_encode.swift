// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ProbeKit

private final class GeometryEncodingLog {
    var calls: [String] = []
}

private struct GeometryRecordingEncoder: Encoder {
    let log: GeometryEncodingLog
    var codingPath: [any CodingKey] { [] }
    var userInfo: [CodingUserInfoKey: Any] { [:] }

    func container<K: CodingKey>(keyedBy type: K.Type) -> KeyedEncodingContainer<K> {
        log.calls.append("keyed")
        return KeyedEncodingContainer(GeometryKeyedEncoder<K>(log: log))
    }
    func unkeyedContainer() -> any UnkeyedEncodingContainer {
        log.calls.append("unkeyed")
        return GeometryEncodingContainer(log: log, kind: "element")
    }
    func singleValueContainer() -> any SingleValueEncodingContainer {
        log.calls.append("single")
        return GeometryEncodingContainer(log: log, kind: "single")
    }
}

private struct GeometryKeyedEncoder<K: CodingKey>: KeyedEncodingContainerProtocol {
    let log: GeometryEncodingLog
    var codingPath: [any CodingKey] { [] }
    func encodeNil(forKey key: K) throws { log.calls.append("keyed.nil " + key.stringValue) }
    func encode<T: Encodable>(_ value: T, forKey key: K) throws {
        log.calls.append("keyed.generic " + key.stringValue + " " + String(describing: T.self))
        throw EncodingError.invalidValue(value, .init(codingPath: [], debugDescription: "unexpected keyed value"))
    }
    func nestedContainer<N: CodingKey>(keyedBy type: N.Type, forKey key: K) -> KeyedEncodingContainer<N> {
        log.calls.append("keyed.nested " + key.stringValue)
        return KeyedEncodingContainer(GeometryKeyedEncoder<N>(log: log))
    }
    func nestedUnkeyedContainer(forKey key: K) -> any UnkeyedEncodingContainer {
        log.calls.append("keyed.nestedUnkeyed " + key.stringValue)
        return GeometryEncodingContainer(log: log, kind: "element")
    }
    func superEncoder() -> any Encoder { GeometryRecordingEncoder(log: log) }
    func superEncoder(forKey key: K) -> any Encoder { GeometryRecordingEncoder(log: log) }
}

private final class GeometryEncodingContainer: UnkeyedEncodingContainer, SingleValueEncodingContainer {
    let log: GeometryEncodingLog
    let kind: String
    var codingPath: [any CodingKey] { [] }
    var count = 0

    init(log: GeometryEncodingLog, kind: String) {
        self.log = log
        self.kind = kind
    }
    func encodeNil() throws {
        log.calls.append(kind + ".nil")
        count += 1
    }
    private func primitive<T>(_ value: T) {
        log.calls.append(kind + ".primitive " + String(describing: T.self) + " " + String(describing: value))
        count += 1
    }
    func encode(_ value: Bool) throws { primitive(value) }
    func encode(_ value: String) throws { primitive(value) }
    func encode(_ value: Double) throws { primitive(value) }
    func encode(_ value: Float) throws { primitive(value) }
    func encode(_ value: Int) throws { primitive(value) }
    func encode(_ value: Int8) throws { primitive(value) }
    func encode(_ value: Int16) throws { primitive(value) }
    func encode(_ value: Int32) throws { primitive(value) }
    func encode(_ value: Int64) throws { primitive(value) }
    func encode(_ value: UInt) throws { primitive(value) }
    func encode(_ value: UInt8) throws { primitive(value) }
    func encode(_ value: UInt16) throws { primitive(value) }
    func encode(_ value: UInt32) throws { primitive(value) }
    func encode(_ value: UInt64) throws { primitive(value) }
    func encode<T: Encodable>(_ value: T) throws {
        log.calls.append(kind + ".generic " + String(describing: T.self))
        count += 1
        if T.self == CGFloat.self || T.self == CGPoint.self || T.self == CGSize.self || T.self == CGVector.self || T.self == CGRect.self {
            try value.encode(to: GeometryRecordingEncoder(log: log))
        } else {
            log.calls.append("generic value " + String(describing: value))
        }
    }
    func nestedContainer<N: CodingKey>(keyedBy type: N.Type) -> KeyedEncodingContainer<N> {
        log.calls.append(kind + ".nestedKeyed")
        count += 1
        return KeyedEncodingContainer(GeometryKeyedEncoder<N>(log: log))
    }
    func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
        log.calls.append(kind + ".nestedUnkeyed")
        count += 1
        return GeometryEncodingContainer(log: log, kind: "element")
    }
    func superEncoder() -> any Encoder {
        log.calls.append(kind + ".superEncoder")
        count += 1
        return GeometryRecordingEncoder(log: log)
    }
}

func probe_CoreGraphics_Geometry_cgrect_custom_encode(_ r: Recorder) {
    let log = GeometryEncodingLog()
    do {
        try CGRect(x: 1.25, y: -2.5, width: 3.75, height: -4.5).encode(to: GeometryRecordingEncoder(log: log))
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
    r.record("calls", log.calls)
}
