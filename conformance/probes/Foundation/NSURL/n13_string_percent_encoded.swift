// SPDX-License-Identifier: Apache-2.0
// N13: dataRepresentation of a URL built from a string with an escaped percent and non-ASCII.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n13_string_percent_encoded(_ r: Recorder) {
    let u = URL(string: "file:///nashi/100%25/caf%C3%A9")
    r.record("data", u.map { [UInt8]($0.dataRepresentation).map { Int($0) } })
    r.record("absoluteString", u?.absoluteString)
}
