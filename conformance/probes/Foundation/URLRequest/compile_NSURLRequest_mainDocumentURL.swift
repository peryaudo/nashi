// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_mainDocumentURL(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, URL?> = \NSURLRequest.mainDocumentURL
    _ = k
    r.record("compiled", true)
}
