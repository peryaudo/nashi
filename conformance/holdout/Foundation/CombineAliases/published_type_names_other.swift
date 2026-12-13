// SPDX-License-Identifier: Apache-2.0
// U1: the names of the alias targets for other type arguments.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_type_names_other(_ r: Recorder) {
    r.record("reflecting", String(reflecting: Published<[String]>.self))
    r.record("publisher_reflecting", String(reflecting: Published<Double?>.Publisher.self))
}
