// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_string_encodingInvalidCharacters(_ r: Recorder) {
    let reference: (String, Bool) -> URL? = URL.init(string:encodingInvalidCharacters:)
    _ = reference
    r.record("compiled", true)
}
