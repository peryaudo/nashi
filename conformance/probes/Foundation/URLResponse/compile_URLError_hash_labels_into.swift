// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_hash_labels_into(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLError) -> (inout Hasher) -> Void = URLError.hash(into:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
