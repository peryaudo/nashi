// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_conforms_nsmutablecopying(_ r: Recorder) {
    func require<T: NSMutableCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableString.self))
}
