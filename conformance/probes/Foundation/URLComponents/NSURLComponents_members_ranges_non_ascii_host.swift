// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_ranges_non_ascii_host(_ r: Recorder) {
    let o = NSURLComponents(string: "https://例え.jp/")!
    let h = o.rangeOfHost, p = o.rangeOfPath
    r.record("host", [h.location, h.length])
    r.record("path", [p.location, p.length])
}
