// SPDX-License-Identifier: Apache-2.0
// Boundary: the Base-64 string of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_empty(_ r: Recorder) {
    r.record("string", Data().base64EncodedString())
}
