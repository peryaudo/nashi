// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_after_body_struct(_ r: Recorder) {
    var q = URLRequest(url: URL(string: "https://example.com/a")!)
    q.httpBody = Data([1, 2, 3])
    q.httpBodyStream = InputStream(data: Data([4]))
    r.record("hasStream", q.httpBodyStream != nil)
    r.record("body", q.httpBody.map { [UInt8]($0) })
}
