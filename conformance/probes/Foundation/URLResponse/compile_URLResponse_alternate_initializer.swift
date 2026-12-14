// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_alternate_initializer(_ r: Recorder) {
    func checkDeclaration() {
        let url = URL(string: "https://example.com/")!
        let _: URLResponse = URLResponse(url: url, mimeType: nil, expectedContentLength: -1, textEncodingName: nil)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
