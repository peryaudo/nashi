// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_uint64_max(_ r: Recorder) {
    let o = NSURLComponents()
    o.port = NSNumber(value: UInt64.max)
    r.record("port", o.port?.intValue)
}
