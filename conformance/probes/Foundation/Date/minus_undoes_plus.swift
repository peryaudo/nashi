// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_undoes_plus(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("backIsOriginal", (date + 0.1) - 0.1 == date)
    r.record("backIsArithmetic", ((date + 0.1) - 0.1).timeIntervalSinceReferenceDate == (0.3 + 0.1) - 0.1)
}
