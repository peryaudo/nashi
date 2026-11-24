// SPDX-License-Identifier: Apache-2.0
// Encoding to Data and decoding from Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_round_trip_data_form(_ r: Recorder) {
    let d = Data([0, 255, 16, 32, 64])
    let back = Data(base64Encoded: d.base64EncodedData())
    r.record("equal", back == d)
}
