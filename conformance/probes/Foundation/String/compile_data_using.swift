// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_data_using(_ r: Recorder) {
    let onString: (String) -> (String.Encoding, Bool) -> Data? = String.data(using:allowLossyConversion:)
    let onSubstring: (Substring) -> (String.Encoding, Bool) -> Data? = Substring.data(using:allowLossyConversion:)
    _ = (onString, onSubstring)
    let defaults: Data? = "a".data(using: .utf8)
    _ = defaults

    r.record("compiled", true)
}
