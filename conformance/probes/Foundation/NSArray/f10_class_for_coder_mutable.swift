// SPDX-License-Identifier: Apache-2.0
// F10: classForCoder of an NSMutableArray of two strings.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

func probe_Foundation_NSArray_f10_class_for_coder_mutable(_ r: Recorder) {
    let a: NSArray = NSMutableArray(array: ["a", "b"])
    r.record("is_nsarray", same(a.classForCoder, NSArray.self))
    r.record("is_nsmutablearray", same(a.classForCoder, NSMutableArray.self))
    r.record("is_dynamic_class", same(a.classForCoder, type(of: a)))
}
