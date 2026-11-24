// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_init_string_encodingInvalidCharacters(_ r: Recorder) {
    let reference: (String, Bool) -> URLComponents? = URLComponents.init(string:encodingInvalidCharacters:)
    _ = reference
    r.record("compiled", true)
}
