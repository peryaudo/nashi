// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_sharedContainerIdentifier(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: String?) {
        let _: String? = value.sharedContainerIdentifier
        value.sharedContainerIdentifier = input
    }
    _ = check
    r.record("compiled", true)
}
