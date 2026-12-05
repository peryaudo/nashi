// SPDX-License-Identifier: Apache-2.0
// K7: whether NSMutableArray is accepted where SendableMetatype is required.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k7_mutable_sendablemetatype(_ r: Recorder) {
    func f<T: SendableMetatype>(_: T.Type) -> Bool { true }
    r.record("accepted", f(NSMutableArray.self))
}
