// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_integer_limit(_ r: Recorder) {
    let powers: [Double] = [0x1p53, 0x1p62, 0x1p63, 0x1p63 - 978307200]
    var texts: [[String]] = []
    for power in powers {
        let values = [power.nextDown, power, power.nextUp, -power.nextDown, -power, -power.nextUp]
        texts.append(values.map { Date(timeIntervalSinceReferenceDate: $0).description })
    }
    r.record("descriptions", texts)
}
