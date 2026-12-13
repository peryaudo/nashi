// SPDX-License-Identifier: Apache-2.0
// Y15: an NSError subclass that declares secure coding, archived under another name, read with and without a mapping back.
import Foundation
import ProbeKit

final class NSCy15h_Error: NSError, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}

func probe_Foundation_NSCoding_y15_h_error_subclass_secure(_ r: Recorder) {
    let o = NSCy15h_Error(domain: "probe.y15h", code: 9, userInfo: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.y15h.RenamedError", for: NSCy15h_Error.self)
    archiver.encode(o, forKey: "root")
    archiver.finishEncoding()
    r.record("archive_error", archiver.error != nil)
    let data = archiver.encodedData
    for mapped in [false, true] {
        let name = mapped ? "mapped" : "unmapped"
        guard let u = try? NSKeyedUnarchiver(forReadingFrom: data) else { r.record(name + "_reader", false); continue }
        u.requiresSecureCoding = true
        if mapped { u.setClass(NSCy15h_Error.self, forClassName: "probe.y15h.RenamedError") }
        let back = u.decodeObject(of: [NSError.self, NSCy15h_Error.self], forKey: "root") as? NSError
        r.record(name + "_got", back != nil)
        r.record(name + "_code", back?.code)
        r.record(name + "_is_subclass", back is NSCy15h_Error)
        r.record(name + "_failed", u.error != nil)
    }
}
