// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_init_response_data(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLResponse, Data) -> CachedURLResponse = CachedURLResponse.init(response:data:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
