// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the module name in the qualified name of the type.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_reflecting_name(_ r: Recorder) {
    r.record("reflecting", String(reflecting: CGFloat.self))
    r.record("describing", String(describing: CGFloat.self))
}
