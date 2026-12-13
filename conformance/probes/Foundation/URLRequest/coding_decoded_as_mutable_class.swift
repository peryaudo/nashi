// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_decoded_as_mutable_class(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    let data = try? NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: true)
    r.record("archived", data != nil)
    if let data {
        let d = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableURLRequest.self, from: data)
        r.record("as_mutable_nil", d == nil)
    }
}
