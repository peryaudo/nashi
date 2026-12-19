// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_UITouch_TouchType_raw_values(_ r: Recorder) {
    let values: [UITouch.TouchType] = [.direct, .indirect, .pencil, .indirectPointer, .stylus]
    let raw = values.map { value in value.rawValue }
    r.record("cases", raw)
    let maximum = raw.max() ?? 0
    r.record("roundTrips", raw.map { value in UITouch.TouchType(rawValue: value)?.rawValue })
    let outside = (-1...(maximum + 1)).filter { value in !raw.contains(value) }
    r.record("outside", outside)
    r.record("outsideResults", outside.map { value in UITouch.TouchType(rawValue: value)?.rawValue })
}
