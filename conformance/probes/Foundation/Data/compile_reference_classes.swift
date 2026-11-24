// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData is a class and NSMutableData is its subclass.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_reference_classes(_ r: Recorder) {
    func need<T: AnyObject>(_: T.Type) {}
    need(NSData.self)
    let up: (NSMutableData) -> NSData = { $0 }
    _ = up
    r.record("compiles", true)
}
