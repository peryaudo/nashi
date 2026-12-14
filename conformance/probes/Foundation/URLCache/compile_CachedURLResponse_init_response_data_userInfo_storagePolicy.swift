// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_init_response_data_userInfo_storagePolicy(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLResponse, Data, [AnyHashable: Any]?, URLCache.StoragePolicy) -> CachedURLResponse = CachedURLResponse.init(response:data:userInfo:storagePolicy:)
        func defaultInfo(_ response: URLResponse) {
            let _: CachedURLResponse = CachedURLResponse(response: response, data: Data(), storagePolicy: .allowed)
        }
        _ = defaultInfo
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
