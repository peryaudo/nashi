// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_decode_error_toplevel_secure(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    let im = m.copy() as! NSURLRequest
    for (tag, obj) in [("immutable", im as NSObject), ("mutable", m as NSObject)] {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: obj, requiringSecureCoding: true) else {
            r.record(tag + "_archived", false)
            continue
        }
        r.record(tag + "_archived", true)
        do {
            let o = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
            r.record(tag + "_ofClass_threw", false)
            r.record(tag + "_ofClass_nil", o == nil)
        } catch {
            let e = error as NSError
            r.record(tag + "_ofClass_threw", true)
            r.record(tag + "_ofClass_domain", e.domain)
            r.record(tag + "_ofClass_code", e.code)
        }
        do {
            let o = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data)
            r.record(tag + "_topLevel_threw", false)
            r.record(tag + "_topLevel_nil", o == nil)
        } catch {
            let e = error as NSError
            r.record(tag + "_topLevel_threw", true)
            r.record(tag + "_topLevel_domain", e.domain)
            r.record(tag + "_topLevel_code", e.code)
        }
    }
}
