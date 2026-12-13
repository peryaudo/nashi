// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols named by the conformances.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_conformances_NSIndexPath(_ r: Recorder) {
    func need<T: NSObject & NSCopying & NSSecureCoding & CVarArg & CustomStringConvertible & CustomDebugStringConvertible & Hashable>(_: T.Type) {}
    need(NSIndexPath.self)
    let x: any NSObjectProtocol = NSIndexPath()
    _ = x
    let h: any _HasCustomAnyHashableRepresentation = NSIndexPath()
    _ = h
    r.record("compiles", true)
}
