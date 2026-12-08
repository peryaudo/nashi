// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString:NSMutableCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_conforms_nsmutablecopying(_ r: Recorder) {
    func require<T: NSMutableCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableAttributedString.self))
}
