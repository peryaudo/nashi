// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) with a ClosedRange passes on the error the predicate throws.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_closed_throwing(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    struct Stop: Error {}
    var threw = false
    do {
        _ = try s.filteredIndexSet(in: 0...20) { value in
            if value == 7 { throw Stop() }
            return true
        }
    } catch is Stop {
        threw = true
    } catch {}
    r.record("threw", threw)
}
