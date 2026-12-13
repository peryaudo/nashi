// SPDX-License-Identifier: Apache-2.0
// Y15: controlled NSError subclass read (override of supportsSecureCoding: true, secure reader: false, allowed: ), mapped back from a renamed class.
import Foundation
import ProbeKit

final class NSCy15i_override_insecure_reader_Error: NSError, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}

func probe_Foundation_NSCoding_y15_i_override_insecure_reader(_ r: Recorder) {
    let o = NSCy15i_override_insecure_reader_Error(domain: "probe.y15i", code: 9, userInfo: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.y15i.Renamed", for: NSCy15i_override_insecure_reader_Error.self)
    archiver.encode(o, forKey: "root")
    archiver.finishEncoding()
    r.record("archive_error", archiver.error != nil)
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { r.record("reader", false); return }
    u.requiresSecureCoding = false
    u.setClass(NSCy15i_override_insecure_reader_Error.self, forClassName: "probe.y15i.Renamed")
    let back = u.decodeObject(forKey: "root") as? NSError
    r.record("got", back != nil)
    r.record("code", back?.code)
    r.record("is_subclass", back is NSCy15i_override_insecure_reader_Error)
    r.record("failed", u.error != nil)
    r.record("error_code", (u.error as NSError?)?.code)
}
