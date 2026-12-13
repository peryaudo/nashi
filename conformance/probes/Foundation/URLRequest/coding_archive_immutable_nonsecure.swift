// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_immutable_nonsecure(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let mm = NSMutableURLRequest(url: u)
    mm.httpMethod = "PUT"
    let m = mm.copy() as! NSURLRequest
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: false)
        r.record("archived", true)
        let obj = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data)
        r.record("decodedNil", obj == nil)
        if let d = obj as? NSURLRequest {
            r.record("method", d.httpMethod)
        }
    } catch {
        r.record("threw", true)
        r.record("threwDomain", (error as NSError).domain)
        r.record("threwCode", (error as NSError).code)
    }
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: false)
        let d = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
        r.record("secureDecodeNil", d == nil)
        r.record("secureDecodeMethod", d?.httpMethod)
    } catch {
        r.record("secureDecodeThrew", true)
        r.record("secureDecodeThrewDomain", (error as NSError).domain)
        r.record("secureDecodeThrewCode", (error as NSError).code)
    }
}
