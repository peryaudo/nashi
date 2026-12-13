// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_subclass_mut_copy_class(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    class SubMut: NSMutableURLRequest {}
    let s = SubMut(url: u)
    let c = s.copy()
    let m = s.mutableCopy()
    r.record("copy_is_sub", c is SubMut)
    r.record("copy_is_mutable", c is NSMutableURLRequest)
    r.record("mutableCopy_is_sub", m is SubMut)
    r.record("mutableCopy_is_mutable", m is NSMutableURLRequest)
}
