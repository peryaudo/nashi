// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_stream_dropped_plain(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.httpBodyStream = InputStream(data: Data([1, 2, 3]))
    let data = try? NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: false)
    r.record("archived", data != nil)
    guard let data else { return }
    let d = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
    r.record("decoded", d != nil)
    r.record("hasStream", d.map { $0.httpBodyStream != nil })
    r.record("body", d?.httpBody.map { [UInt8]($0) })
}
