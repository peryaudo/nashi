// SPDX-License-Identifier: Apache-2.0
// init() is one element with other zeros in a Set.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_init_empty_hashes_like_zero(_ r: Recorder) {
    r.record("count", Set([Decimal(), Decimal(0), Decimal(string: "0.00", locale: posix)!]).count)
}
