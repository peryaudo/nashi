// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_shared(_ r: Recorder) {
    func checkDeclaration() {
        let value: URLCache = URLCache.shared
        URLCache.shared = value
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
