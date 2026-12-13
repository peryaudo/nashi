// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_zero_step(_ r: Recorder) {
    let o = NSURLComponents(string: "http://h/")!
    o.port = NSNumber(value: 0)
    r.record("port", o.port?.intValue)
}
