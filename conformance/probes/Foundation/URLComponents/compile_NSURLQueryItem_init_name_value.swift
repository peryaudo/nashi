// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLQueryItem_init_name_value(_ r: Recorder) {
    let reference: (String, String?) -> NSURLQueryItem = NSURLQueryItem.init(name:value:)
    _ = reference
    r.record("compiled", true)
}
