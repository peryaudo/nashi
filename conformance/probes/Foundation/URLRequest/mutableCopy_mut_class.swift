// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mutableCopy_mut_class(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let m = NSMutableURLRequest(url: u)
    let c = m.mutableCopy()
    r.record("is_mutable", c is NSMutableURLRequest)
    r.record("same", (c as AnyObject) === m)
}
