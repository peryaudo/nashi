// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_image_scale_equality(_ r: Recorder) {
    let all: [Image.Scale] = [.small, .medium, .large]
    r.record("equal", all.map { left in all.map { left == $0 } })
    r.record("distinctCount", Set(all + all).count)
    r.record("hashEqual", all.map { $0.hashValue == $0.hashValue })
}
