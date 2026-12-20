// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_comparisons(_ r: Recorder) {
    let equal = #Predicate<Int> { $0 == 5 }
    let unequal = #Predicate<Int> { $0 != 5 }
    let less = #Predicate<Int> { $0 < 5 }
    let lessEqual = #Predicate<Int> { $0 <= 5 }
    let greater = #Predicate<Int> { $0 > 5 }
    let greaterEqual = #Predicate<Int> { $0 >= 5 }
    for (key, predicate) in [("equal", equal), ("unequal", unequal), ("less", less), ("lessEqual", lessEqual), ("greater", greater), ("greaterEqual", greaterEqual)] {
        r.record(key, [4, 5, 6].map { try? predicate.evaluate($0) })
    }
}
