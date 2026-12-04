// SPDX-License-Identifier: Apache-2.0
// S7: keysOfEntries(options: .concurrent, passingTest:) on 50 entries keeping even values: the keys, sorted.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_s7_concurrent_keysOfEntries(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<50).map { num($0) }, forKeys: (0..<50).map { str(String(format: "k%02d", $0)) })
    let keys = d.keysOfEntries(options: .concurrent, passingTest: { _, v, _ in (int(v) ?? 1) % 2 == 0 })
    r.record("keys", keys.compactMap { $0.base as? String }.sorted())
}
