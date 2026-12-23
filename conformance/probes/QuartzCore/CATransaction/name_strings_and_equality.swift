// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_name_strings_and_equality(_ r: Recorder) {
    let names: [CAMediaTimingFunctionName] = [.linear, .easeIn, .easeOut, .easeInEaseOut, .default]
    r.record("raw", names.map { $0.rawValue })
    let a = CAMediaTimingFunction(name: .easeIn)
    let b = CAMediaTimingFunction(name: .easeIn)
    let c = CAMediaTimingFunction(controlPoints: 0.42, 0, 1, 1)
    r.record("sameInstance", a === b)
    r.record("equalNamed", a == b)
    r.record("equalHash", a.hashValue == b.hashValue)
    r.record("equalCustom", a == c)
    r.record("nameFromRaw", CAMediaTimingFunctionName(rawValue: names[1].rawValue) == .easeIn)
}
