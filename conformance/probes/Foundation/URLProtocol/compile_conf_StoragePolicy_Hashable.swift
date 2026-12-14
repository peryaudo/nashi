// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_conf_StoragePolicy_Hashable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: Hashable>(_ type: T.Type) {}
        require(URLCache.StoragePolicy.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
