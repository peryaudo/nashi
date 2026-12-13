// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: SendableMetatype: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSKeyValueOperator_conforms_sendablemetatype(_ r: Recorder) {
func require<T: SendableMetatype>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueOperator.self)
    _ = f
    r.record("compiled", true)
}
