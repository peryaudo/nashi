// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString:Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableAttributedString.self))
}
