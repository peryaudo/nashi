// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_infinity(_ r: Recorder) {
    let o = NSURLComponents()
    o.port = NSNumber(value: Double.infinity)
    r.record("port", o.port?.intValue)
}
