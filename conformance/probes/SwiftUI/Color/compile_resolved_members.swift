// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_resolved_members(_ r: Recorder) {
    let _: (Color.RGBColorSpace, Float, Float, Float, Float) -> Color.Resolved = {
        Color.Resolved(colorSpace: $0, red: $1, green: $2, blue: $3, opacity: $4)
    }
    let _: () -> Color.Resolved = { Color.Resolved(red: 0, green: 0, blue: 0) }
    let reference = { (value: inout Color.Resolved) in
        value.red = 0
        value.green = 0
        value.blue = 0
        value.linearRed = 0
        value.linearGreen = 0
        value.linearBlue = 0
        value.opacity = 0
        let _: [Float] = [value.red, value.green, value.blue, value.linearRed, value.linearGreen, value.linearBlue, value.opacity]
        let _: CGColor = value.cgColor
        let _: String = value.description
        var hasher = Hasher()
        value.hash(into: &hasher)
        let _: Bool = value == value
    }
    _ = reference
    let _: (Color.Resolved, any Encoder) throws -> Void = { try $0.encode(to: $1) }
    let _: (any Decoder) throws -> Color.Resolved = { try Color.Resolved(from: $0) }
    r.record("compiles", true)
}
