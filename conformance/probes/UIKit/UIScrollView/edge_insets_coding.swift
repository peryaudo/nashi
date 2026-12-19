// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_coding(_ r: Recorder) {
    let value = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    let data = try! JSONEncoder().encode(value)
    r.record("encoded", String(decoding: data, as: UTF8.self))
    let decoded = try! JSONDecoder().decode(UIEdgeInsets.self, from: data)
    r.record("equal", decoded == value)
}
