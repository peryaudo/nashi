// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b3_roundtrip_value_other_E: Error {
    case a
    case pair(Int, String)
}

enum PE_b3_roundtrip_value_other_Other: Error {
    case a
}

func probe_Foundation_NSError_b3_roundtrip_value_other(_ r: Recorder) {
    let v = PE_b3_roundtrip_value_other_E.pair(-1, "")
    let n = v as NSError
    let back = (n as any Error) as? PE_b3_roundtrip_value_other_E
    r.record("succeeds", back != nil)
    if case .pair(let i, let s)? = back {
        r.record("payload", [String(i), s])
    }
    r.record("other_type_is_nil", ((n as any Error) as? PE_b3_roundtrip_value_other_Other) == nil)
    let viaAny = (n as Any) as? PE_b3_roundtrip_value_other_E
    r.record("via_any_succeeds", viaAny != nil)
    if case .pair(let i, let s)? = viaAny {
        r.record("via_any_payload", [String(i), s])
    }
}
