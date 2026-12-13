// SPDX-License-Identifier: Apache-2.0
// N12: rejected-looking bytes with a base URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n12_data_bad_authority_with_base(_ r: Recorder) {
    let base = NSURL(string: "http://nashi.example/dir/")
    let n = NSURL(dataRepresentation: Data("http://[".utf8), relativeTo: base as URL?)
    let absolute: String? = n.absoluteString
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absolute)
    r.record("data", [UInt8](n.dataRepresentation).map { Int($0) })
}
