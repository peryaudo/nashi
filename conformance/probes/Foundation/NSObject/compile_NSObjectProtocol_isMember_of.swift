// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.isMember(of:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_isMember_of(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.isMember(of: NSObject.self) }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
