// SPDX-License-Identifier: Apache-2.0
// N13: dataRepresentation of a file path URL and of the URL from its own text (/nashi/café).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n13_file_nonascii(_ r: Recorder) {
    let u = URL(filePath: "/nashi/café")
    let v = URL(string: u.absoluteString)
    r.record("absoluteString", u.absoluteString)
    r.record("file_data", [UInt8](u.dataRepresentation).map { Int($0) })
    r.record("string_data", v.map { [UInt8]($0.dataRepresentation).map { Int($0) } })
    r.record("ns_file_data", [UInt8]((u as NSURL).dataRepresentation).map { Int($0) })
}
