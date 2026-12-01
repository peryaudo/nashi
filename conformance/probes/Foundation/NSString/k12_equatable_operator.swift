// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k12_equatable_operator(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a: NSString = ns("abc")
    let b: NSString = ns("abc")
    let c: NSString = ns("abd")
    r.record("same_text", a == b)
    r.record("other_text", a == c)
}
