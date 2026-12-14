// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_copy_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (CachedURLResponse) -> (NSZone?) -> Any = CachedURLResponse.copy(with:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
