// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_mainDocumentURL(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, URL?> = \URLRequest.mainDocumentURL
    _ = k
    r.record("compiled", true)
}
