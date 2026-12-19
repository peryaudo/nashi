// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_UIGestureRecognizer_State_raw_values(_ r: Recorder) {
    let values: [UIGestureRecognizer.State] = [.possible, .began, .changed, .ended, .cancelled, .failed, .recognized]
    let raw = values.map { value in value.rawValue }
    r.record("cases", raw)
    let maximum = raw.max() ?? 0
    r.record("roundTrips", raw.map { value in UIGestureRecognizer.State(rawValue: value)?.rawValue })
    let outside = (-1...(maximum + 1)).filter { value in !raw.contains(value) }
    r.record("outside", outside)
    r.record("outsideResults", outside.map { value in UIGestureRecognizer.State(rawValue: value)?.rawValue })
}
