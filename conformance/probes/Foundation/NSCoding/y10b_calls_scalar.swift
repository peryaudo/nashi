// SPDX-License-Identifier: Apache-2.0
// Y10b: the calls an NSKeyedArchiver subclass sees from encodeEncodable(7, forKey: "s"). May end the process.
import Foundation
import ProbeKit

final class NSC_y10b_calls_scalar_Archiver: NSKeyedArchiver {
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
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key + " " + kind(object))
        super.encode(object, forKey: key)
    }
    override func encode(_ value: Int, forKey key: String) {
        log.append("encode(Int) " + key + " \(value)")
        super.encode(value, forKey: key)
    }
    override func encode(_ value: Int32, forKey key: String) {
        log.append("encode(Int32) " + key + " \(value)")
        super.encode(value, forKey: key)
    }
    override func encode(_ value: Int64, forKey key: String) {
        log.append("encode(Int64) " + key + " \(value)")
        super.encode(value, forKey: key)
    }
    override func encode(_ value: Bool, forKey key: String) {
        log.append("encode(Bool) " + key + " \(value)")
        super.encode(value, forKey: key)
    }
    override func encode(_ value: Double, forKey key: String) {
        log.append("encode(Double) " + key + " \(value)")
        super.encode(value, forKey: key)
    }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        log.append("encodeBytes " + key + " \(length)")
        super.encodeBytes(bytes, length: length, forKey: key)
    }
}

func probe_Foundation_NSCoding_y10b_calls_scalar(_ r: Recorder) {
    let archiver = NSC_y10b_calls_scalar_Archiver()
    var threw = false
    do {
        try archiver.encodeEncodable(7, forKey: "s")
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("log", archiver.log)
}
