// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray:ExpressibleByArrayLiteral: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_conforms_expressiblebyarrayliteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableArray.self))
}
