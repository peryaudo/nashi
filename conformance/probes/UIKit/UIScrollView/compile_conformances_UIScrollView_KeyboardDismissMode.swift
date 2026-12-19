// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_conformances_UIScrollView_KeyboardDismissMode(_ r: Recorder) {
    func check0<T: BitwiseCopyable>(_ type: T.Type) {}
    check0(UIScrollView.KeyboardDismissMode.self)
    func check1<T: Equatable>(_ type: T.Type) {}
    check1(UIScrollView.KeyboardDismissMode.self)
    func check2<T: Hashable>(_ type: T.Type) {}
    check2(UIScrollView.KeyboardDismissMode.self)
    func check3<T: RawRepresentable>(_ type: T.Type) {}
    check3(UIScrollView.KeyboardDismissMode.self)
    func check4<T: Sendable>(_ type: T.Type) {}
    check4(UIScrollView.KeyboardDismissMode.self)
    func check5<T: SendableMetatype>(_ type: T.Type) {}
    check5(UIScrollView.KeyboardDismissMode.self)
    r.record("compiled", true)
}
