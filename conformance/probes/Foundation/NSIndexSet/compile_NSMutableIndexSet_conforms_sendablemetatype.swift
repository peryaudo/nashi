// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet:SendableMetatype: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableIndexSet.self))
}
