// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.isKind(of:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_isKind_of(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.isKind(of: NSObject.self) }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
