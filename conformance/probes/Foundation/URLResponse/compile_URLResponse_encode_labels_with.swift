// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_encode_labels_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLResponse) -> (NSCoder) -> Void = URLResponse.encode(with:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
