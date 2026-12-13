// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_linear_supports_secure_coding(_ r: Recorder) {
    r.record("supports", UnitConverterLinear.supportsSecureCoding)
}
