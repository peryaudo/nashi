// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b5_dynamic_casts_E: Error {
    case a, b
}

func probe_Foundation_NSError_b5_dynamic_casts(_ r: Recorder) {
    let v: any Error = PE_b5_dynamic_casts_E.b
    let direct = v as NSError
    r.record("is_NSError", (v as Any) is NSError)
    let dynamic = (v as Any) as? NSError
    r.record("as_NSError_nonnil", dynamic != nil)
    r.record("as_NSError_same", dynamic.map { $0.domain == direct.domain && $0.code == direct.code } ?? false)
    let object = (v as AnyObject) as? NSError
    r.record("anyobject_nonnil", object != nil)
    r.record("anyobject_same", object.map { $0.domain == direct.domain && $0.code == direct.code } ?? false)
}
