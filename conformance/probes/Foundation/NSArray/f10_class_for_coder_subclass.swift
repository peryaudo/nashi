// SPDX-License-Identifier: Apache-2.0
// F10: classForCoder of an NSObject subclass that overrides nothing.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

private final class Plain: NSObject {}

func probe_Foundation_NSArray_f10_class_for_coder_subclass(_ r: Recorder) {
    r.record("is_own_class", same(Plain().classForCoder, Plain.self))
}
