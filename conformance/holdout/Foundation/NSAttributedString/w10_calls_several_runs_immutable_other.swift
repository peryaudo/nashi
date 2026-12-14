// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func makeRuns(_ text: String, _ parts: [(Int, [NSAttributedString.Key: Any])])
    -> NSMutableAttributedString {
    let result = NSMutableAttributedString(string: text)
    var start = 0
    for (length, attributes) in parts {
        result.setAttributes(attributes, range: NSRange(location: start, length: length))
        start += length
    }
    return result
}

final class AttributedArchiveCalls_several_runs_immutable_other: NSCoder {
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
    override var allowsKeyedCoding: Bool { true }
    override var requiresSecureCoding: Bool { false }
    override func encode(_ object: Any?) {
        log.append("encode(_:) " + kind(object))
    }
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key + " " + kind(object))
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

func probe_Foundation_NSAttributedString_w10_calls_several_runs_immutable_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let j = NSAttributedString.Key("w.extra")
    let mutable = makeRuns("starlit", [(1, [k: 4]), (3, [k: 8]), (3, [k: 9, j: "v"])])

    let coder = AttributedArchiveCalls_several_runs_immutable_other()
    let original = NSAttributedString(attributedString: mutable)
    original.encode(with: coder)
    r.record("calls", coder.log)
}
