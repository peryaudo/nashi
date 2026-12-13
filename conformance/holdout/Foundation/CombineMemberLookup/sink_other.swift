// SPDX-License-Identifier: Apache-2.0
// CombineAliases U5: sink on a published property's publisher with no import of Combine in the module. Add no other
// import to any file of this area.
import Foundation
import ProbeKit

func probe_Foundation_CombineMemberLookup_sink_other(_ r: Recorder) {
    final class Model {
        @Published var title = "draft"
    }
    let model = Model()
    var titles: [String] = []
    let subscription = model.$title.sink { titles.append($0) }
    model.title = "final"
    model.title = ""
    r.record("titles", titles)
    withExtendedLifetime(subscription) {}
}
