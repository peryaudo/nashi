// SPDX-License-Identifier: Apache-2.0
// S11: as the public probe s11_b_false_fresh_decode, on an archive that also holds a string.
// May end the process.
import Foundation
import ProbeKit

/// A class that adopts NSCoding and not NSSecureCoding.
final class NSC_s11_b_false_fresh_decode_other_Plain: NSObject, NSCoding {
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

func probe_Foundation_NSCoding_s11_b_false_fresh_decode_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSString(string: "s"), forKey: "s")
    archiver.encode(NSC_s11_b_false_fresh_decode_other_Plain(), forKey: "o")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.requiresSecureCoding = false
    let value = u.decodeObject(forKey: "o")
    r.record("is_plain", value is NSC_s11_b_false_fresh_decode_other_Plain)
    r.record("value_is_nil", value == nil)
    let error = u.error.map { $0 as NSError }
    r.record("error_domain", error?.domain)
    r.record("error_code", error?.code)
}
