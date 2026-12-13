// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class NashiPortNumber: NSNumber, @unchecked Sendable {
    override var intValue: Int { 8080 }
}

func probe_Foundation_URLComponents_NSURLComponents_members_port_subclass_intvalue(_ r: Recorder) {
    let o = NSURLComponents()
    let n = NashiPortNumber(value: 5)
    o.port = n
    r.record("value", o.port?.intValue)
    r.record("string", o.string)
    r.record("sameAcrossReads", o.port === o.port)
}
