// SPDX-License-Identifier: Apache-2.0
// Y16: unkeyed NSCoder encode calls. May end the process.
import Foundation
import ProbeKit

private final class RecordingCoder: NSCoder {
    var keyed = true
    var values: [String: Any] = [:]
    var log: [String] = []
    private func kind(_ o: Any?) -> String {
        guard let o = o else { return "nil" }
        if o is NSString { return "NSString" }
        if o is NSNumber { return "NSNumber" }
        if o is NSArray { return "NSArray" }
        if o is NSDictionary { return "NSDictionary" }
        if o is NSData { return "NSData" }
        return "other"
    }
    override var allowsKeyedCoding: Bool { keyed }
    override var requiresSecureCoding: Bool { false }
    override func encode(_ object: Any?) {
        log.append("encode(_:) " + kind(object))
    }
    override func encode(_ object: Any?, forKey key: String) {
        values[key] = object
        log.append("encode(_:forKey:) " + key + " " + kind(object))
    }
    override func containsValue(forKey key: String) -> Bool {
        log.append("containsValue " + key)
        return values[key] != nil
    }
    override func decodeObject(forKey key: String) -> Any? {
        log.append("decodeObject " + key)
        return values[key]
    }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) {
        log.append("encodeConditionalObject " + key + " " + kind(object))
    }
    override func encode(_ value: Bool, forKey key: String) {
        log.append("encode(Bool) " + key + " \(value)")
    }
    override func encode(_ value: Int, forKey key: String) {
        log.append("encode(Int) " + key + " \(value)")
    }
    override func encode(_ value: Int32, forKey key: String) {
        log.append("encode(Int32) " + key + " \(value)")
    }
    override func encode(_ value: Int64, forKey key: String) {
        log.append("encode(Int64) " + key + " \(value)")
    }
    override func encode(_ value: Float, forKey key: String) {
        log.append("encode(Float) " + key + " \(Double(value))")
    }
    override func encode(_ value: Double, forKey key: String) {
        log.append("encode(Double) " + key + " \(value)")
    }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        var list: [UInt8] = []
        if let bytes = bytes { list = Array(UnsafeBufferPointer(start: bytes, count: length)) }
        log.append("encodeBytes " + key + " \(length) \(list)")
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue " + String(cString: type))
    }
}

func probe_Foundation_NSOrderedSet_y16_unkeyed_encode(_ r: Recorder) {
    let coder = RecordingCoder()
    coder.keyed = false
    NSOrderedSet(object: "a").encode(with: coder)
    r.record("calls", coder.log)
}
