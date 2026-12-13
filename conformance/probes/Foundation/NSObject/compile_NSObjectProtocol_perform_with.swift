// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.perform(_:with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_perform_with(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Unmanaged<AnyObject>? { o.perform(NSSelectorFromString("isEqual:"), with: o) }
    let g: (NSObject) -> Unmanaged<AnyObject>? = f
    _ = g
    r.record("compiled", true)
}
