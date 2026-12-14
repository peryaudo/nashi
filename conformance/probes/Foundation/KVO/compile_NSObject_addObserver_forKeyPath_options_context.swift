// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.addObserver(_:forKeyPath:options:context:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_addObserver_forKeyPath_options_context(_ r: Recorder) {
    let f: (NSObject, NSObject, String, NSKeyValueObservingOptions, UnsafeMutableRawPointer?) -> Void = {
        $0.addObserver($1, forKeyPath: $2, options: $3, context: $4)
    }
    let g: (NSObject, NSObject, String) -> Void = { $0.addObserver($1, forKeyPath: $2, context: nil) }
    _ = (f, g)
    r.record("compiled", true)
}
