// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_l9_class_error_other_E: LocalizedError, @unchecked Sendable {
    var text: String
    init(text: String) { self.text = text }
    var errorDescription: String? { text }
}

func probe_Foundation_NSError_l9_class_error_other(_ r: Recorder) {
    let c = PE_l9_class_error_other_E(text: "one")
    let n = (c as any Error) as NSError
    r.record("before", n.localizedDescription)
    c.text = "two"
    r.record("after", n.localizedDescription)
}
