// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_identity(_ r: Recorder) {
    let o = NSURLComponents()
    let n = NSNumber(value: 80)
    o.port = n
    r.record("sameAsSet", o.port === n)
    r.record("sameAcrossReads", o.port === o.port)
    r.record("value", o.port?.intValue)
}
