// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_StoragePolicy_init_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: (UInt) -> URLCache.StoragePolicy? = URLCache.StoragePolicy.init(rawValue:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
