// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the mirror's subject type is CGFloat or the native Double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_subject_type(_ r: Recorder) {
    let x = CGFloat(1.5)
    r.record("reflecting", String(describing: Mirror(reflecting: x).subjectType))
    r.record("customMirror", String(describing: x.customMirror.subjectType))
}
