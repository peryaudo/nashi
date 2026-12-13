// SPDX-License-Identifier: Apache-2.0
// U1: whether Foundation.Published and Combine.Published are one type.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_published_same_type_as_combine(_ r: Recorder) {
    let foundation: Any.Type = Foundation.Published<Int>.self
    let combine: Any.Type = Combine.Published<Int>.self
    r.record("equal", foundation == combine)
    r.record("same_identifier", ObjectIdentifier(foundation) == ObjectIdentifier(combine))
    r.record("publisher_equal", Foundation.Published<Int>.Publisher.self == Combine.Published<Int>.Publisher.self)
}
