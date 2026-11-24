// SPDX-License-Identifier: Apache-2.0
// The description of two bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_description_two_bytes(_ r: Recorder) {
    r.record("description", Data([1, 2]).description)
}
