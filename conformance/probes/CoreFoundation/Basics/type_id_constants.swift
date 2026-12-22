// SPDX-License-Identifier: Apache-2.0
// U1: the two type identifiers, compared with themselves and each other.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_constants(_ r: Recorder) {
    r.record("boolean_stable", CFBooleanGetTypeID() == CFBooleanGetTypeID())
    r.record("data_stable", CFDataGetTypeID() == CFDataGetTypeID())
    r.record("boolean_differs_from_data", CFBooleanGetTypeID() != CFDataGetTypeID())
}
