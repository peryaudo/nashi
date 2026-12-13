// SPDX-License-Identifier: Apache-2.0
// U1: the names of the types that the alias Published and its nested Publisher resolve to.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_type_names(_ r: Recorder) {
    r.record("describing", String(describing: Published<Int>.self))
    r.record("reflecting", String(reflecting: Published<Int>.self))
    r.record("publisher_describing", String(describing: Published<String>.Publisher.self))
    r.record("publisher_reflecting", String(reflecting: Published<String>.Publisher.self))
}
