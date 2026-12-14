// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocolClient_didCancel(_ r: Recorder) {
    func checkDeclaration() {
        func check(_ client: any URLProtocolClient) {
            let _: (URLProtocol, URLAuthenticationChallenge) -> Void = client.urlProtocol(_:didCancel:)
        }
        _ = check
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
