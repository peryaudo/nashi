// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.validateValue(_:forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_validateValue_forKeyPath(_ r: Recorder) {
    let f: (NSObject, AutoreleasingUnsafeMutablePointer<AnyObject?>, String) throws -> Void = { try $0.validateValue($1, forKeyPath: $2) }
    _ = f
    r.record("compiled", true)
}
