// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_reverse_comparator_other(_ r: Recorder) {
    let original = NSSortDescriptor(key: "self", ascending: true, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    let result = original.reversedSortDescriptor
    r.record("is_descriptor", result is NSSortDescriptor)
    guard let reversed = result as? NSSortDescriptor else { return }
    r.record("is_new", reversed !== original)
    r.record("key_matches", reversed.key == original.key)
    r.record("ascending", reversed.ascending)
    r.record("selector_matches", reversed.selector == original.selector)
    r.record("key_path_matches", reversed.keyPath == original.keyPath)
    r.record("comparison", reversed.compare(NSNumber(value: 5), to: NSNumber(value: 8)).rawValue)
    let twice = reversed.reversedSortDescriptor as? NSSortDescriptor
    r.record("twice_equals_original", twice?.isEqual(original))
}
