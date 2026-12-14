// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_httpBodyStream(_ r: Recorder) {
    let key: KeyPath<NSURLRequest, InputStream?> = \NSURLRequest.httpBodyStream
    _ = key
    r.record("compiled", true)
}
