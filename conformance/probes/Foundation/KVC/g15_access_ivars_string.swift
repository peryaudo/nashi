// SPDX-License-Identifier: Apache-2.0
// G15: accessInstanceVariablesDirectly on the runtime class of a bridged NSString.
import Foundation
import ProbeKit

func probe_Foundation_KVC_g15_access_ivars_string(_ r: Recorder) {
    func direct(_ s: NSString) -> Bool { type(of: s).accessInstanceVariablesDirectly }
    r.record("empty", direct(String() as NSString))
    r.record("short_ascii", direct(String(repeating: "a", count: 3) as NSString))
    r.record("long_ascii", direct(String(repeating: "a", count: 80) as NSString))
    r.record("non_ascii", direct(String(repeating: "\u{3042}", count: 40) as NSString))
    r.record("declared", NSString.accessInstanceVariablesDirectly)
}
