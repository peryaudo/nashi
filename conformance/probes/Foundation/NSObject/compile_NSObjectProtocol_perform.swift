// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.perform(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_perform(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Unmanaged<AnyObject>? { o.perform(NSSelectorFromString("description")) }
    let g: (NSObject) -> Unmanaged<AnyObject>? = f
    _ = g
    r.record("compiled", true)
}
