// SPDX-License-Identifier: Apache-2.0
// S11: a class without NSSecureCoding decoded after requiresSecureCoding was set to false on a
// fresh unarchiver from init(forReadingFrom:). May end the process.
import Foundation
import ProbeKit

/// A class that adopts NSCoding and not NSSecureCoding.
final class NSC_s11_b_false_fresh_decode_Plain: NSObject, NSCoding {
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s11_b_false_fresh_decode(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSC_s11_b_false_fresh_decode_Plain(), forKey: "x")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = false
    let value = u.decodeObject(forKey: "x")
    r.record("is_plain", value is NSC_s11_b_false_fresh_decode_Plain)
    r.record("value_is_nil", value == nil)
    let error = u.error.map { $0 as NSError }
    r.record("error_domain", error?.domain)
    r.record("error_code", error?.code)
}
