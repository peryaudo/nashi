// SPDX-License-Identifier: Apache-2.0
// Boundary: three bytes give no padding.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_three_bytes(_ r: Recorder) {
    r.record("string", Data([0x68, 0x69, 0x21]).base64EncodedString())
}
