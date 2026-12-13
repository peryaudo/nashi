// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_partition_set_other_mut(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    q.cookiePartitionIdentifier = "other"
    r.record("value", q.cookiePartitionIdentifier)
}
