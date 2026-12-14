// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_stream_default_mut(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.com/default")!)
    r.record("hasStream", request.httpBodyStream != nil)
}
