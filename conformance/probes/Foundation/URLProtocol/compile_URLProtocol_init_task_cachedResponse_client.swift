// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_init_task_cachedResponse_client(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLSessionTask, CachedURLResponse?, (any URLProtocolClient)?) -> URLProtocol = URLProtocol.init(task:cachedResponse:client:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
