// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_legacy_URL_label(_ r: Recorder) {
    // Asks the compiler whether the pre-Swift-3 argument label is accepted.
    let request = NSURLRequest(URL: URL(string: "https://example.com/a")!)
    _ = request
    r.record("compiled", true)
}
