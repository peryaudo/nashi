// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLQueryItem_value(_ r: Recorder) {
    let reference: WritableKeyPath<URLQueryItem, String?> = \.value
    _ = reference
    r.record("compiled", true)
}
