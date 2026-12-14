// SPDX-License-Identifier: Apache-2.0
// F10: classForKeyedArchiver of an NSObject subclass that overrides classForCoder only.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

private final class Substituting: NSObject {
    override var classForCoder: AnyClass { NSString.self }
}

func probe_Foundation_NSArray_f10_class_for_coder_override(_ r: Recorder) {
    let c: AnyClass? = Substituting().classForKeyedArchiver
    r.record("is_nil", c == nil)
    guard let c else { return }
    r.record("is_coder_answer", same(c, NSString.self))
    r.record("is_own_class", same(c, Substituting.self))
}
