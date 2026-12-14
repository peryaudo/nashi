// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_initRawValue_StoragePolicy(_ r: Recorder) {
    func checkDeclaration() {
        let _: (UInt) -> URLCache.StoragePolicy? = URLCache.StoragePolicy.init(rawValue:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
