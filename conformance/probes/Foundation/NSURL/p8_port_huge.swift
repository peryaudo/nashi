// SPDX-License-Identifier: Apache-2.0
// P8: port as an NSNumber.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p8_port_huge(_ r: Recorder) {
    let n = NSURL(string: "http://example.com:99999999999999999999999/")
    r.record("isNil", n == nil)
    r.record("port_isNil", n.map { $0.port == nil })
    r.record("port_intValue", n?.port?.intValue)
    r.record("port_stringValue", n?.port?.stringValue)
}
