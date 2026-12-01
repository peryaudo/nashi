// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b4_plain_to_swift_type_E: Error {
    case first, second
}

func probe_Foundation_NSError_b4_plain_to_swift_type(_ r: Recorder) {
    let bridged = PE_b4_plain_to_swift_type_E.first as NSError
    r.record("first_code", bridged.code)
    let plain = NSError(domain: bridged.domain, code: bridged.code)
    r.record("cast_is_nil", ((plain as any Error) as? PE_b4_plain_to_swift_type_E) == nil)
}
