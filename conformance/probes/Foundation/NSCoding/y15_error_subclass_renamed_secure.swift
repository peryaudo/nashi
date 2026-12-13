// SPDX-License-Identifier: Apache-2.0
// Y15: an NSError subclass archived under another name, read securely with and without a mapping back.
import Foundation
import ProbeKit

final class NSCy15_RenamedError: NSError, @unchecked Sendable {}

func probe_Foundation_NSCoding_y15_error_subclass_renamed_secure(_ r: Recorder) {
    let o = NSCy15_RenamedError(domain: "probe.y15", code: 9, userInfo: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.y15.RenamedError", for: NSCy15_RenamedError.self)
    archiver.encode(o, forKey: "root")
    archiver.finishEncoding()
    let data = archiver.encodedData
    for mapped in [false, true] {
        let name = mapped ? "mapped" : "unmapped"
        guard let u = try? NSKeyedUnarchiver(forReadingFrom: data) else { r.record(name + "_reader", false); continue }
        u.requiresSecureCoding = true
        if mapped { u.setClass(NSCy15_RenamedError.self, forClassName: "probe.y15.RenamedError") }
        let back = u.decodeObject(of: [NSError.self, NSCy15_RenamedError.self], forKey: "root") as? NSError
        r.record(name + "_got", back != nil)
        r.record(name + "_code", back?.code)
        r.record(name + "_is_subclass", back is NSCy15_RenamedError)
        r.record(name + "_failed", u.error != nil)
    }
}
