// SPDX-License-Identifier: Apache-2.0
// Interaction: the Base-64 string of a slice encodes only the slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_slice(_ r: Recorder) {
    let d = Data("xxhello".utf8)
    r.record("string", d[2...].base64EncodedString())
}
