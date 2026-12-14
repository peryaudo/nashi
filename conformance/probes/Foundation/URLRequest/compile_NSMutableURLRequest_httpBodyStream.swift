// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_httpBodyStream(_ r: Recorder) {
    let key: ReferenceWritableKeyPath<NSMutableURLRequest, InputStream?> = \NSMutableURLRequest.httpBodyStream
    _ = key
    r.record("compiled", true)
}
