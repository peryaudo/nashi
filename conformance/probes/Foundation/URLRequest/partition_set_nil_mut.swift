// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_partition_set_nil_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.cookiePartitionIdentifier = "p"
    q.cookiePartitionIdentifier = nil
    r.record("value", q.cookiePartitionIdentifier)
}
