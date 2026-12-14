// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_encode_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> (NSCoder) -> Void = { $0.encode }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
