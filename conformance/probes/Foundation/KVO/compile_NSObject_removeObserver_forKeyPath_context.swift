// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.removeObserver(_:forKeyPath:context:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_removeObserver_forKeyPath_context(_ r: Recorder) {
    let f: (NSObject, NSObject, String, UnsafeMutableRawPointer?) -> Void = { $0.removeObserver($1, forKeyPath: $2, context: $3) }
    _ = f
    r.record("compiled", true)
}
