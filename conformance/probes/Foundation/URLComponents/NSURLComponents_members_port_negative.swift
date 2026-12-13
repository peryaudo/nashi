// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_negative(_ r: Recorder) {
    let o = NSURLComponents(string: "http://h/")!
    let before = o.port?.intValue
    o.port = NSNumber(value: -1)
    r.record("before", before)
    r.record("after", o.port?.intValue)
}
