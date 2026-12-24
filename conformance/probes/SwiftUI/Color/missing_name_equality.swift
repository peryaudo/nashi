// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ first: Color, _ second: Color) {
    r.record(key + ".equal", first == second)
    r.record(key + ".sameHash", first.hashValue == second.hashValue)
}

private func components(_ c: Color.Resolved) -> [Double] {
    [Double(c.red), Double(c.green), Double(c.blue), Double(c.opacity)]
}

private func linearComponents(_ c: Color.Resolved) -> [Double] {
    [Double(c.linearRed), Double(c.linearGreen), Double(c.linearBlue), Double(c.opacity)]
}

private func environment(_ scheme: ColorScheme) -> EnvironmentValues {
    var values = EnvironmentValues()
    values.colorScheme = scheme
    return values
}

@MainActor
func probe_SwiftUI_Color_missing_name_equality(_ r: Recorder) {
    compare(r, "repeated", Color("NashiAbsentColorAsset"), Color("NashiAbsentColorAsset"))
    compare(r, "mainBundle", Color("NashiAbsentColorAsset"), Color("NashiAbsentColorAsset", bundle: .main))
    compare(r, "otherName", Color("NashiAbsentColorAsset"), Color("NashiOtherAbsentColor"))
    compare(r, "clear", Color("NashiAbsentColorAsset"), Color.clear)
    r.record("bundled", components(Color("NashiOtherAbsentColor", bundle: .main).resolve(in: environment(.light))))
}
