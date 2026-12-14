// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_StoragePolicy_allowed(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLCache.StoragePolicy = .allowed
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
