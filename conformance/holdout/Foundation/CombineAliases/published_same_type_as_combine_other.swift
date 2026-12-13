// SPDX-License-Identifier: Apache-2.0
// U1: whether the nested publisher reached by both module names is one type.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_published_same_type_as_combine_other(_ r: Recorder) {
    let foundation: Any.Type = Foundation.Published<[String]>.Publisher.self
    let combine: Any.Type = Combine.Published<[String]>.Publisher.self
    r.record("equal", foundation == combine)
}
