// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocolClient_wasRedirectedTo(_ r: Recorder) {
    func checkDeclaration() {
        func check(_ client: any URLProtocolClient) {
            let _: (URLProtocol, URLRequest, URLResponse) -> Void = client.urlProtocol(_:wasRedirectedTo:redirectResponse:)
        }
        _ = check
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
