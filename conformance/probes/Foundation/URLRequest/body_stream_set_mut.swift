// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_set_mut(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.com/upload")!)
    let stream = InputStream(data: Data([1, 2]))
    request.httpBodyStream = stream
    r.record("sameStream", request.httpBodyStream === stream)
}
