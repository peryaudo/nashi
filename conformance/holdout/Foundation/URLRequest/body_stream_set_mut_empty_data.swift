// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_set_mut_empty_data(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.org/empty")!)
    let stream = InputStream(data: Data())
    request.httpBodyStream = stream
    r.record("sameStream", request.httpBodyStream === stream)
}
