// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.observeValue(forKeyPath:of:change:context:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_observeValue_forKeyPath_of_change_context(_ r: Recorder) {
    let f: (NSObject, String?, Any?, [NSKeyValueChangeKey: Any]?, UnsafeMutableRawPointer?) -> Void = {
        $0.observeValue(forKeyPath: $1, of: $2, change: $3, context: $4)
    }
    _ = f
    r.record("compiled", true)
}
