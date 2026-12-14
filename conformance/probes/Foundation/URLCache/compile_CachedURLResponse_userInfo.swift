// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_userInfo(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<CachedURLResponse, [AnyHashable : Any]?> = \CachedURLResponse.userInfo
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
