// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLQueryItem_value(_ r: Recorder) {
    let reference: KeyPath<NSURLQueryItem, String?> = \NSURLQueryItem.value
    _ = reference
    r.record("compiled", true)
}
