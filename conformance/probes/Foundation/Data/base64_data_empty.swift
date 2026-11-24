// SPDX-License-Identifier: Apache-2.0
// Boundary: the Base-64 data of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_data_empty(_ r: Recorder) {
    r.record("count", Data().base64EncodedData().count)
}
