// SPDX-License-Identifier: Apache-2.0
// L5: propertyListFromData on a failing input with both pointers nil: nil, and the process goes on.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_l5_obsolete_read_nil_pointers(_ r: Recorder) {
    let v = PropertyListSerialization.propertyListFromData(Data(), mutabilityOption: [], format: nil, errorDescription: nil)
    r.record("is_nil", v == nil)
    r.record("went_on", true)
}
