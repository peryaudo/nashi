// SPDX-License-Identifier: Apache-2.0
// E3: bytes that are not a URL. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e3_empty_with_base(_ r: Recorder) {
    func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }
    let base: URL? = URL(string: "http://example.com/a/")!
    let raw: [UInt8] = []
    let u = URL(dataRepresentation: Data(raw), relativeTo: base)
    r.record("url_isNil", u == nil)
    let n = NSURL(dataRepresentation: Data(raw), relativeTo: base)
    let a: String? = n.absoluteString
    r.record("relativeString", n.relativeString)
    r.record("absoluteString_isNil", a == nil)
    r.record("absoluteString", a)
    r.record("path_isNil", n.path == nil)
    r.record("bytes", bytes(n.dataRepresentation))
}
