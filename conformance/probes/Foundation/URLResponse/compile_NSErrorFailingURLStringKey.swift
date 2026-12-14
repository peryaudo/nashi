// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSErrorFailingURLStringKey(_ r: Recorder) {
    func checkDeclaration() {
        let url = URL(string: "https://example.com/")!
        let _: URLError = URLError(.badURL, userInfo: [NSURLErrorFailingURLErrorKey: url])
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
