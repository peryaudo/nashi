// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_init_request_cachedResponse_client(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLRequest, CachedURLResponse?, (any URLProtocolClient)?) -> URLProtocol = URLProtocol.init(request:cachedResponse:client:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
