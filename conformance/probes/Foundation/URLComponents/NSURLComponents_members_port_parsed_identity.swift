// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_port_parsed_identity(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h:81/")!
    r.record("value", o.port?.intValue)
    r.record("sameAcrossReads", o.port === o.port)
    let c = o.copy() as! NSURLComponents
    r.record("copyValue", c.port?.intValue)
    r.record("objCTypeIsInteger", o.port.map { "qQlLiIsScC".contains(String(cString: /bin/bash.objCType)) })
}
