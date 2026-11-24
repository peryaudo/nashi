// SPDX-License-Identifier: Apache-2.0
// Boundary: two bytes give one padding character.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_two_bytes(_ r: Recorder) {
    r.record("string", Data([0x68, 0x69]).base64EncodedString())
}
