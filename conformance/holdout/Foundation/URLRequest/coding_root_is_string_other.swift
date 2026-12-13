// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_root_is_string_other(_ r: Recorder) {
    let data = try? NSKeyedArchiver.archivedData(withRootObject: NSNumber(value: 3), requiringSecureCoding: true)
    r.record("archived", data != nil)
    if let data {
        do {
            let d = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
            r.record("threw", false)
            r.record("result_nil", d == nil)
        } catch {
            let e = error as NSError
            r.record("threw", true)
            r.record("domain", e.domain)
            r.record("code", e.code)
        }
    }
}
