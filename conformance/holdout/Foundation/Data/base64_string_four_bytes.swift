// SPDX-License-Identifier: Apache-2.0
// Four bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_four_bytes(_ r: Recorder) {
    r.record("string", Data([1, 2, 3, 4]).base64EncodedString())
}
