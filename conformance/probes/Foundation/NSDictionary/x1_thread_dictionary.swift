// SPDX-License-Identifier: Apache-2.0
// X1: Thread.current.threadDictionary: its class, a value set by subscript read back, and gone after removeObject(forKey:).
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_x1_thread_dictionary(_ r: Recorder) {
    let td = Thread.current.threadDictionary
    let key = "Foundation_NSDictionary_x1_thread_dictionary"
    r.record("is_mutable", td.isKind(of: NSMutableDictionary.self))
    td[key] = num(5)
    r.record("value", int(td[key]))
    td.removeObject(forKey: key)
    r.record("gone", td[key] == nil)
}
