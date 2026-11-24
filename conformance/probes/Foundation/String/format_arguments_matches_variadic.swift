// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_matches_variadic(_ r: Recorder) {
    let viaArray = String(format: "%@-%05d-%x", arguments: ["id", 42, 255])
    let viaVariadic = String(format: "%@-%05d-%x", "id", 42, 255)
    r.record("viaArray", viaArray)
    r.record("same", viaArray == viaVariadic)
}
