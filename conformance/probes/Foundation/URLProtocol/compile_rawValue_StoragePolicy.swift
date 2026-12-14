// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_rawValue_StoragePolicy(_ r: Recorder) {
    func checkDeclaration() {
        func raw(_ policy: URLCache.StoragePolicy) -> UInt { policy.rawValue }
        _ = raw
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
