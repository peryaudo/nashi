// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private final class AffineCodingDecodingLog {
    var calls: [String] = []
    private var scalarIndex = 0
    private let scalars: [Double] = [1.25, -2.5, 3.75, -4.5, 5.25, -6.5]

    func nextScalar() throws -> Double {
        guard scalarIndex < scalars.count else {
            throw DecodingError.valueNotFound(Double.self, .init(codingPath: [], debugDescription: "out of scalars"))
        }
        defer { scalarIndex += 1 }
        return scalars[scalarIndex]
    }
}

private struct AffineCodingRecordingDecoder: Decoder {
    let log: AffineCodingDecodingLog
    var codingPath: [any CodingKey] { [] }
    var userInfo: [CodingUserInfoKey: Any] { [:] }
    func container<K: CodingKey>(keyedBy type: K.Type) throws -> KeyedDecodingContainer<K> {
        log.calls.append("keyed")
        throw DecodingError.typeMismatch(K.self, .init(codingPath: [], debugDescription: "unexpected keyed container"))
    }
    func unkeyedContainer() throws -> any UnkeyedDecodingContainer {
        log.calls.append("unkeyed")
        return AffineCodingDecodingContainer(log: log, kind: "element")
    }
    func singleValueContainer() throws -> any SingleValueDecodingContainer {
        log.calls.append("single")
        return AffineCodingDecodingContainer(log: log, kind: "single")
    }
}

private final class AffineCodingDecodingContainer: UnkeyedDecodingContainer, SingleValueDecodingContainer {
    let log: AffineCodingDecodingLog
    let kind: String
    var codingPath: [any CodingKey] { [] }
    var currentIndex = 0
    var count: Int? { 6 }
    var isAtEnd: Bool { currentIndex >= 6 }

    init(log: AffineCodingDecodingLog, kind: String) {
        self.log = log
        self.kind = kind
    }
    func decodeNil() -> Bool {
        log.calls.append(kind + ".nil")
        return false
    }
    private func primitive<T>(_ type: T.Type) throws -> Double {
        log.calls.append(kind + ".primitive " + String(describing: type))
        currentIndex += 1
        return try log.nextScalar()
    }
    private func unexpected<T>(_ type: T.Type) throws -> T {
        log.calls.append(kind + ".primitive " + String(describing: type))
        throw DecodingError.typeMismatch(type, .init(codingPath: [], debugDescription: "unexpected primitive"))
    }
    func decode(_ type: Bool.Type) throws -> Bool { try unexpected(type) }
    func decode(_ type: String.Type) throws -> String { try unexpected(type) }
    func decode(_ type: Double.Type) throws -> Double { try primitive(type) }
    func decode(_ type: Float.Type) throws -> Float { Float(try primitive(type)) }
    func decode(_ type: Int.Type) throws -> Int { try unexpected(type) }
    func decode(_ type: Int8.Type) throws -> Int8 { try unexpected(type) }
    func decode(_ type: Int16.Type) throws -> Int16 { try unexpected(type) }
    func decode(_ type: Int32.Type) throws -> Int32 { try unexpected(type) }
    func decode(_ type: Int64.Type) throws -> Int64 { try unexpected(type) }
    func decode(_ type: UInt.Type) throws -> UInt { try unexpected(type) }
    func decode(_ type: UInt8.Type) throws -> UInt8 { try unexpected(type) }
    func decode(_ type: UInt16.Type) throws -> UInt16 { try unexpected(type) }
    func decode(_ type: UInt32.Type) throws -> UInt32 { try unexpected(type) }
    func decode(_ type: UInt64.Type) throws -> UInt64 { try unexpected(type) }
    func decode<T: Decodable>(_ type: T.Type) throws -> T {
        log.calls.append(kind + ".generic " + String(describing: type))
        currentIndex += 1
        return try T(from: AffineCodingRecordingDecoder(log: log))
    }
    func nestedContainer<N: CodingKey>(keyedBy type: N.Type) throws -> KeyedDecodingContainer<N> {
        log.calls.append(kind + ".nestedKeyed")
        throw DecodingError.typeMismatch(N.self, .init(codingPath: [], debugDescription: "unexpected keyed container"))
    }
    func nestedUnkeyedContainer() throws -> any UnkeyedDecodingContainer {
        log.calls.append(kind + ".nestedUnkeyed")
        currentIndex += 1
        return AffineCodingDecodingContainer(log: log, kind: "element")
    }
    func superDecoder() throws -> any Decoder {
        log.calls.append(kind + ".superDecoder")
        currentIndex += 1
        return AffineCodingRecordingDecoder(log: log)
    }
}

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_coding_custom_decode(_ r: Recorder) {
    let log = AffineCodingDecodingLog()
    do {
        let value = try CGAffineTransform(from: AffineCodingRecordingDecoder(log: log))
        r.record("components", values(value))
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
    r.record("calls", log.calls)
}
