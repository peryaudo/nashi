// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_StoragePolicy_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLCache.StoragePolicy, UInt> = \URLCache.StoragePolicy.rawValue
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
