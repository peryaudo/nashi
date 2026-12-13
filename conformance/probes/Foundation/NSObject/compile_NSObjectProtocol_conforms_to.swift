// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.conforms(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_conforms_to(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.conforms(to: NSCopying.self) }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
