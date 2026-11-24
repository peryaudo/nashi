// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_description_basic(_ r: Recorder) {
    r.record("description", Measurement(value: 5, unit: UnitLength.kilometers).description)
}
