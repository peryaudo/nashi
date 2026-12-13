// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Score: Unit, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_supports_secure_coding(_ r: Recorder) {
    r.record("unit", Unit.supportsSecureCoding)
    r.record("dimension", Dimension.supportsSecureCoding)
    r.record("length", UnitLength.supportsSecureCoding)
    r.record("temperature", UnitTemperature.supportsSecureCoding)
    r.record("subclass", Score.supportsSecureCoding)
}
