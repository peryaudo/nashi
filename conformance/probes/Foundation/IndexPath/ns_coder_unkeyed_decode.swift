// SPDX-License-Identifier: Apache-2.0
// Unspecified (U44): whether a matching unkeyed reader restores what encode(with:) wrote.
import Foundation
import ProbeKit

final class IndexPathUnkeyedReader: NSCoder {
    var calls: [String] = []
    var stored: [[UInt8]] = []
    var next = 0
    override var allowsKeyedCoding: Bool { false }
    override func version(forClassName className: String) -> Int { 0 }

    private func width(_ code: Character) -> Int {
        switch code {
        case "c", "C", "B": return 1
        case "s", "S": return 2
        case "i", "I", "l", "L": return 4
        case "q", "Q": return 8
        default: return 0
        }
    }
    private func size(_ type: String) -> Int {
        if type.count == 1 { return width(type.first!) }
        if type.hasPrefix("["), type.hasSuffix("]") {
            let body = type.dropFirst().dropLast()
            let count = Int(body.prefix(while: { $0.isNumber })) ?? 0
            let code = body.drop(while: { $0.isNumber })
            return code.count == 1 ? count * width(code.first!) : 0
        }
        return 0
    }
    private func hex(_ bytes: [UInt8]) -> String {
        bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined(separator: " ")
    }
    private func take(_ target: UnsafeMutableRawPointer, limit: Int) {
        guard next < stored.count else { return }
        let bytes = stored[next]
        next += 1
        guard !bytes.isEmpty else { return }
        bytes.withUnsafeBytes { target.copyMemory(from: $0.baseAddress!, byteCount: min(limit, $0.count)) }
    }

    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        let code = String(cString: type)
        let bytes = [UInt8](UnsafeRawBufferPointer(start: addr, count: size(code)))
        calls.append("encodeValue " + code + ": " + hex(bytes))
        stored.append(bytes)
    }
    override func encodeBytes(_ byteaddr: UnsafeRawPointer?, length: Int) {
        let bytes = [UInt8](UnsafeRawBufferPointer(start: byteaddr, count: byteaddr == nil ? 0 : length))
        calls.append("encodeBytes \(length): " + hex(bytes))
        stored.append(bytes)
    }
    override func encode(_ data: Data) {
        calls.append("encodeData: " + hex([UInt8](data)))
        stored.append([UInt8](data))
    }
    override func encode(_ object: Any?) {
        calls.append("encodeObject " + (object == nil ? "nil" : "value"))
    }
    override func encode(_ object: Any?, forKey key: String) {
        calls.append("encodeObjectForKey " + key)
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size limit: Int) {
        let code = String(cString: type)
        calls.append("decodeValueSize " + code)
        take(data, limit: limit)
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        let code = String(cString: type)
        calls.append("decodeValue " + code)
        take(data, limit: size(code))
    }
    override func decodeData() -> Data? {
        calls.append("decodeData")
        guard next < stored.count else { return nil }
        next += 1
        return Data(stored[next - 1])
    }
    override func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        calls.append("decodeBytes")
        let bytes = next < stored.count ? stored[next] : []
        next += 1
        lengthp.pointee = bytes.count
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bytes.count + 1)
        buffer.initialize(from: bytes + [0], count: bytes.count + 1)
        return UnsafeMutableRawPointer(buffer)
    }
    override func decodeObject() -> Any? {
        calls.append("decodeObject")
        return nil
    }
}

func probe_Foundation_IndexPath_ns_coder_unkeyed_decode(_ r: Recorder) {
    for (label, values) in [("empty", [Int]()), ("one", [5]), ("two", [1, 2]), ("large", [-1, 8192, 3])] {
        let coder = IndexPathUnkeyedReader()
        NSIndexPath(indexes: values, length: values.count).encode(with: coder)
        coder.calls = []
        let back = NSIndexPath(coder: coder)
        r.record(label + ".calls", coder.calls)
        r.record(label + ".decoded", back != nil)
        r.record(label + ".indexes", back.map { Array($0 as IndexPath) })
    }
}
