// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Score: Unit, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_copy_zone(_ r: Recorder) {
    let plain = Unit(symbol: "pts")
    r.record("plainZone", (plain.copy(with: nil) as AnyObject) === plain)
    r.record("plainCopy", (plain.copy() as AnyObject) === plain)
    let score = Score(symbol: "goal")
    r.record("subclassZone", (score.copy(with: nil) as AnyObject) === score)
    r.record("subclassCopy", (score.copy() as AnyObject) === score)
}
