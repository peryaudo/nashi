// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_vector_double(_ r: Recorder) {
    var value = 3.0
    value.scale(by: 0.25)
    r.record("quarter", value)
    value.scale(by: -2)
    r.record("negated", value)
    r.record("squared", value.magnitudeSquared)
    value.scale(by: 0)
    r.record("zeroed", value)
    r.record("zeroSquared", Double.zero.magnitudeSquared)
}
