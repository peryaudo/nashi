// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_alternate_initializer(_ r: Recorder) {
    func checkDeclaration() {
        let url = URL(string: "https://example.com/")!
        let _: HTTPURLResponse? = HTTPURLResponse(url: url, statusCode: 204, httpVersion: nil, headerFields: nil)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
