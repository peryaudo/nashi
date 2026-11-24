// SPDX-License-Identifier: Apache-2.0
// The description of 1,000,000 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_description_large(_ r: Recorder) {
    r.record("description", Data(count: 1_000_000).description)
}
