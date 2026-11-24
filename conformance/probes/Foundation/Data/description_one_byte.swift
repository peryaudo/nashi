// SPDX-License-Identifier: Apache-2.0
// Boundary: the description of one byte (singular or plural).
import Foundation
import ProbeKit

func probe_Foundation_Data_description_one_byte(_ r: Recorder) {
    r.record("description", Data([7]).description)
}
