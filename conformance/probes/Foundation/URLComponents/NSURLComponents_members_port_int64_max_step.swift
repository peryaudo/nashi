// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_int64_max_step(_ r: Recorder) {
    let o = NSURLComponents()
    o.port = NSNumber(value: Int64.max)
    r.record("port", o.port?.intValue)
}
