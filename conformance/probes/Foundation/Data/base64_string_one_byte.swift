// SPDX-License-Identifier: Apache-2.0
// Boundary: one byte gives two padding characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_one_byte(_ r: Recorder) {
    r.record("string", Data([0x68]).base64EncodedString())
}
