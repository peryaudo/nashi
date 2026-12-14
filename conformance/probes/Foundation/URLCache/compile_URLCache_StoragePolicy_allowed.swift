// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_StoragePolicy_allowed(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLCache.StoragePolicy = URLCache.StoragePolicy.allowed
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
