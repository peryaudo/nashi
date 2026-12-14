// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_StoragePolicy_allowedInMemoryOnly(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLCache.StoragePolicy = URLCache.StoragePolicy.allowedInMemoryOnly
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
