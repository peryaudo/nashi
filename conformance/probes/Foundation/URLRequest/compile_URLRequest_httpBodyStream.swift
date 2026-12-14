// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_httpBodyStream(_ r: Recorder) {
    let key: WritableKeyPath<URLRequest, InputStream?> = \URLRequest.httpBodyStream
    _ = key
    r.record("compiled", true)
}
