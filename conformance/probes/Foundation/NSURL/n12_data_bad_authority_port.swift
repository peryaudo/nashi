// SPDX-License-Identifier: Apache-2.0
// N12: NSURL(dataRepresentation:) with bytes the parser may reject (http://host:port:99/).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n12_data_bad_authority_port(_ r: Recorder) {
    let n = NSURL(dataRepresentation: Data("http://host:port:99/".utf8), relativeTo: nil)
    let absolute: String? = n.absoluteString
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absolute)
    r.record("data", [UInt8](n.dataRepresentation).map { Int($0) })
}
