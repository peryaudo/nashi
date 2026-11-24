// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLQueryItem_name(_ r: Recorder) {
    let reference: WritableKeyPath<URLQueryItem, String> = \.name
    _ = reference
    r.record("compiled", true)
}
