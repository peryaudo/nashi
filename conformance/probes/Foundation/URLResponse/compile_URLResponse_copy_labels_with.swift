// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_copy_labels_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLResponse) -> (NSZone?) -> Any = URLResponse.copy(with:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
