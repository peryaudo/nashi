// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_x1_bridged_underlying_other_E: Error {
    case a
    case p(Int)
}

func probe_Foundation_NSError_x1_bridged_underlying_other(_ r: Recorder) {
    let v = PE_x1_bridged_underlying_other_E.p(-11)
    let cast = NSError(domain: "probe.NSError.x1_bridged_underlying_other", code: 1, userInfo: [NSUnderlyingErrorKey: v as NSError])
    let list = cast.underlyingErrors
    r.record("cast_count", list.count)
    if case .p(let i)? = list.first as? PE_x1_bridged_underlying_other_E {
        r.record("cast_payload", i)
    } else {
        r.record("cast_payload_missing", true)
    }
    let bare = NSError(domain: "probe.NSError.x1_bridged_underlying_other", code: 2, userInfo: [NSUnderlyingErrorKey: v as Any])
    let bareList = bare.underlyingErrors
    r.record("bare_count", bareList.count)
    if case .p(let i)? = bareList.first as? PE_x1_bridged_underlying_other_E {
        r.record("bare_payload", i)
    } else {
        r.record("bare_payload_missing", true)
    }
}
