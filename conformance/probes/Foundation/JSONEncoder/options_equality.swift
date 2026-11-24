// SPDX-License-Identifier: Apache-2.0
// Equality does not depend on the order of an array literal.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_equality(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let a: F = [.prettyPrinted, .sortedKeys]
    let b: F = [.sortedKeys, .prettyPrinted]
    r.record("equal", a == b)
    r.record("differs", a != F.prettyPrinted)
}
