// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_copy_twin(_ r: Recorder) {
    let original = NSMeasurement(doubleValue: 0.75, unit: Unit(symbol: "goals"))
    r.record("zone", (original.copy(with: nil) as AnyObject) === original)
    let copy = original.copy() as? NSMeasurement
    r.record("value", copy?.doubleValue)
    r.record("symbol", copy?.unit.symbol)
    let twin = NSMeasurement(doubleValue: 0.75, unit: Unit(symbol: "goals"))
    r.record("isEqual", original.isEqual(twin))
    r.record("hashEqual", original.hash == twin.hash)
}
