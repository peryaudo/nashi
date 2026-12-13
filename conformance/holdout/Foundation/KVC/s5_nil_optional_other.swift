// SPDX-License-Identifier: Apache-2.0
// T5: a nil for an optional NSNumber property clears it.
import Foundation
import ProbeKit

private final class Box: NSObject {
    @objc var amount: NSNumber? = 12
}

func probe_Foundation_KVC_s5_nil_optional_other(_ r: Recorder) {
    let o = Box()
    o.setValue(nil, forKey: "amount")
    r.record("is_nil", o.amount == nil)
}
