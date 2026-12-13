// SPDX-License-Identifier: Apache-2.0
// G15: accessInstanceVariablesDirectly on the runtime class of an NSMutableString.
import Foundation
import ProbeKit

func probe_Foundation_KVC_g15_access_ivars_mutable_string(_ r: Recorder) {
    func direct(_ s: NSMutableString) -> Bool { type(of: s).accessInstanceVariablesDirectly }
    r.record("empty", direct(NSMutableString()))
    r.record("short_ascii", direct(NSMutableString(string: "abc")))
    r.record("long_ascii", direct(NSMutableString(string: String(repeating: "a", count: 80))))
    r.record("non_ascii", direct(NSMutableString(string: String(repeating: "\u{3042}", count: 40))))
    r.record("declared", NSMutableString.accessInstanceVariablesDirectly)
}
