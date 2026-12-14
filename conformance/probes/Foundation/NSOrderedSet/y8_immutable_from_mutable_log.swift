// SPDX-License-Identifier: Apache-2.0
// Y8: immutable initializer replaying a mutable set encode log.
import Foundation
import ProbeKit

private func xmlArrayContents(_ value: Any) throws -> String {
    let data = try PropertyListSerialization.data(fromPropertyList: [value], format: .xml, options: 0)
    let xml = String(decoding: data, as: UTF8.self)
    guard let start = xml.range(of: "<array>"),
          let end = xml.range(of: "</array>", range: start.upperBound..<xml.endIndex) else {
        return ""
    }
    return xml[start.upperBound..<end.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
}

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

private func leaf(_ value: Any) -> Any {
    guard let contents = try? xmlArrayContents(value) else { return "<non-leaf>" }
    if contents.hasPrefix("<string"), let string = value as? String { return string }
    guard let number = value as? NSNumber else { return "<non-leaf>" }
    if contents == "<true/>" { return ["boolean": true] }
    if contents == "<false/>" { return ["boolean": false] }
    if contents.hasPrefix("<real>") { return ["real": number.doubleValue] }
    if contents.hasPrefix("<integer>") { return ["integer": number.intValue] }
    return "<non-leaf>"
}

private func recordSet(_ r: Recorder, _ result: Any?) {
    r.record("result_is_nil", result == nil)
    r.record("is_array", result is NSArray)
    r.record("is_set", result is NSSet)
    guard let set = result as? NSOrderedSet else {
        r.record("is_ordered_set", false)
        return
    }
    r.record("is_ordered_set", set.isKind(of: NSOrderedSet.self))
    r.record("is_mutable", set.isKind(of: NSMutableOrderedSet.self))
    r.record("members", set.array.map(leaf))
}

func probe_Foundation_NSOrderedSet_y8_immutable_from_mutable_log(_ r: Recorder) {
    let coder = RecordingCoder()
    NSMutableOrderedSet(array: ["c", "a", "b"]).encode(with: coder)
    coder.log.removeAll()
    let decoded = NSOrderedSet(coder: coder)
    r.record("calls", coder.log)
    recordSet(r, decoded)
}
