// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_nil_struct(_ r: Recorder) {
    var q = URLRequest(url: URL(string: "https://example.com/a")!)
    r.record("initial", q.httpBodyStream != nil)
    q.httpBodyStream = InputStream(data: Data([4]))
    q.httpBodyStream = nil
    r.record("afterNil", q.httpBodyStream != nil)
}
