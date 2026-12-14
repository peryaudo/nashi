// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_value_labels_forHTTPHeaderField(_ r: Recorder) {
    func checkDeclaration() {
        let _: (HTTPURLResponse) -> (String) -> String? = HTTPURLResponse.value(forHTTPHeaderField:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
