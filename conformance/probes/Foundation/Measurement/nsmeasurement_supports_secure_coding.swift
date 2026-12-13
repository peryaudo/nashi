// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_supports_secure_coding(_ r: Recorder) {
    r.record("supports", NSMeasurement.supportsSecureCoding)
}
