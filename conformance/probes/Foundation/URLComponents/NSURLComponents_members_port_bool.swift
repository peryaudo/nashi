// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_bool(_ r: Recorder) {
    let o = NSURLComponents()
    let n = NSNumber(value: true)
    o.port = n
    r.record("value", o.port?.intValue)
    r.record("sameAsSet", o.port === n)
    r.record("sameAcrossReads", o.port === o.port)
}
