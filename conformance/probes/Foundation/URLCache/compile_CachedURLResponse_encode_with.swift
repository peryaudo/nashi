// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_encode_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (CachedURLResponse) -> (NSCoder) -> Void = CachedURLResponse.encode(with:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
