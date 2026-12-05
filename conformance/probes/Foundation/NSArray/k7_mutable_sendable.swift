// SPDX-License-Identifier: Apache-2.0
// K7: whether NSMutableArray is accepted where Sendable is required.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k7_mutable_sendable(_ r: Recorder) {
    func f<T: Sendable>(_: T.Type) -> Bool { true }
    r.record("accepted", f(NSMutableArray.self))
}
