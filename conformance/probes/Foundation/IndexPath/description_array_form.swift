// SPDX-License-Identifier: Apache-2.0
// description of paths is the Array text of the indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_description_array_form(_ r: Recorder) {
    let ps: [IndexPath] = [[], [5], [1, 2], [1, 2, 3], [-1, Int.max]]
    r.record("description", ps.map { $0.description })
}
