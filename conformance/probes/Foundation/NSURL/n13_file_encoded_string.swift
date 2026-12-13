// SPDX-License-Identifier: Apache-2.0
// N13: dataRepresentation of a file path URL and of the URL from its own text (/nashi/a%20b).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n13_file_encoded_string(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a%20b")
    let v = URL(string: u.absoluteString)
    r.record("absoluteString", u.absoluteString)
    r.record("file_data", [UInt8](u.dataRepresentation).map { Int($0) })
    r.record("string_data", v.map { [UInt8]($0.dataRepresentation).map { Int($0) } })
    r.record("ns_file_data", [UInt8]((u as NSURL).dataRepresentation).map { Int($0) })
}
