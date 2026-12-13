// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_legacy_URL_label(_ r: Recorder) {
    // The compiler refuses the URL: label and names url: as the replacement; this builds with it.
    let request = NSURLRequest(url: URL(string: "https://example.com/a")!)
    r.record("url", request.url?.absoluteString)
}
