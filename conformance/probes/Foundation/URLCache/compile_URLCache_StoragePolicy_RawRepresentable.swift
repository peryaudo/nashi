// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_StoragePolicy_RawRepresentable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: RawRepresentable>(_: T.Type) {}
        require(URLCache.StoragePolicy.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
