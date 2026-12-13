// SPDX-License-Identifier: Apache-2.0
// R2: NSData(coder:) on an unkeyed coder that yields data [7, 0, 255]: requests and result.
import Foundation
import ProbeKit

private func hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func describe(_ object: Any?) -> String {
    guard let object = object else { return "nil" }
    if let d = object as? Data { return "data:" + hex(d) }
    if object is String { return "string" }
    return "other"
}
private func nsd(_ b: [UInt8], mutable: Bool) -> NSData {
    var d = Data(b)
    if mutable { return NSMutableData(data: d) }
    d.append(contentsOf: [])
    return NSData(data: d)
}
private func bytes(_ d: NSData) -> [Int] { Array(Data(referencing: d)).map { Int($0) } }

private final class Enc: NSCoder {
    var log: [String] = []
    let keyed: Bool
    init(keyed: Bool) { self.keyed = keyed; super.init() }
    override var allowsKeyedCoding: Bool { keyed }
    override func encode(_ value: Int, forKey key: String) { log.append("Int \(key) \(value)") }
    override func encode(_ value: Int32, forKey key: String) { log.append("Int32 \(key) \(value)") }
    override func encode(_ value: Int64, forKey key: String) { log.append("Int64 \(key) \(value)") }
    override func encode(_ value: Bool, forKey key: String) { log.append("Bool \(key) \(value)") }
    override func encode(_ object: Any?, forKey key: String) { log.append("object \(key) " + describe(object)) }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { log.append("conditional \(key) " + describe(object)) }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        log.append("bytes \(key) \(length) " + hex(bytes.map { Data(bytes: $0, count: length) } ?? Data()))
    }
    override func encode(_ object: Any?) { log.append("encode " + describe(object)) }
    override func encode(_ data: Data) { log.append("encodeData " + hex(data)) }
    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        log.append("bytes \(length) " + hex(bytes.map { Data(bytes: $0, count: length) } ?? Data()))
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("value " + String(cString: type))
    }
}

private final class Dec: NSCoder {
    let keyed: Bool
    let payload: Data?
    let hasKey: Bool
    var log: [String] = []
    var failed: [String] = []
    var stored: NSError?
    var buffers: [UnsafeMutablePointer<UInt8>] = []
    init(keyed: Bool, payload: Data?, hasKey: Bool) { self.keyed = keyed; self.payload = payload; self.hasKey = hasKey; super.init() }
    deinit { for b in buffers { b.deallocate() } }
    override var allowsKeyedCoding: Bool { keyed }
    override var error: (any Error)? { stored }
    override func failWithError(_ error: any Error) {
        let ns = error as NSError
        failed.append("\(ns.domain) \(ns.code)")
        stored = ns
    }
    override func containsValue(forKey key: String) -> Bool { log.append("contains \(key)"); return hasKey }
    override func decodeObject(forKey key: String) -> Any? {
        log.append("object \(key)")
        return hasKey ? payload.map { NSData(data: $0) } : nil
    }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        log.append("bytes \(key)")
        guard hasKey, let d = payload else { lengthp?.pointee = 0; return nil }
        let p = UnsafeMutablePointer<UInt8>.allocate(capacity: Swift.max(d.count, 1))
        for (i, b) in d.enumerated() { p[i] = b }
        buffers.append(p)
        lengthp?.pointee = d.count
        return UnsafePointer(p)
    }
    override func decodeObject() -> Any? { log.append("decodeObject"); return payload.map { NSData(data: $0) } }
    override func decodeData() -> Data? { log.append("decodeData"); return payload }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("value " + String(cString: type))
    }
}

func probe_Foundation_ValueClasses_r2_coder_decode_unkeyed_bytes(_ r: Recorder) {
    let coder = Dec(keyed: false, payload: Data([7, 0, 255]), hasKey: false)
    let d = NSData(coder: coder)
    r.record("nil", d == nil)
    r.record("bytes", d.map { bytes($0) })
    r.record("mutable", d.map { $0 is NSMutableData })
    r.record("requests", coder.log)
    r.record("failed", coder.failed)
    r.record("error_set", coder.error != nil)
}
