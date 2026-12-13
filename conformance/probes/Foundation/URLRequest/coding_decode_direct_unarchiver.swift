// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_decode_direct_unarchiver(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.httpMethod = "PUT"
    let im = m.copy() as! NSURLRequest
    for (tag, obj) in [("immutable", im as NSObject), ("mutable", m as NSObject)] {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: obj, requiringSecureCoding: true) else {
            r.record(tag + "_archived", false)
            continue
        }
        for secure in [false, true] {
            let t = tag + (secure ? "_secure" : "_plain")
            do {
                let u = try NSKeyedUnarchiver(forReadingFrom: data)
                u.requiresSecureCoding = secure
                let o = u.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
                r.record(t + "_nil", o == nil)
                r.record(t + "_isURLRequest", o is NSURLRequest)
                r.record(t + "_isMutable", o is NSMutableURLRequest)
                r.record(t + "_method", (o as? NSURLRequest)?.httpMethod)
                let e = u.error as NSError?
                r.record(t + "_hasError", e != nil)
                r.record(t + "_domain", e?.domain)
                r.record(t + "_code", e?.code)
                u.finishDecoding()
            } catch {
                r.record(t + "_initThrew", true)
            }
            do {
                let u = try NSKeyedUnarchiver(forReadingFrom: data)
                u.requiresSecureCoding = secure
                let o = u.decodeObject(of: NSURLRequest.self, forKey: NSKeyedArchiveRootObjectKey)
                r.record(t + "_ofClass_nil", o == nil)
                r.record(t + "_ofClass_method", o?.httpMethod)
                let e = u.error as NSError?
                r.record(t + "_ofClass_domain", e?.domain)
                r.record(t + "_ofClass_code", e?.code)
                u.finishDecoding()
            } catch {
                r.record(t + "_ofClass_initThrew", true)
            }
        }
    }
}
