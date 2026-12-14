// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_conf_StoragePolicy_SendableMetatype(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: SendableMetatype>(_ type: T.Type) {}
        require(URLCache.StoragePolicy.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
