// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_ShowDetailTargetDidChangeMessage_conforms_NotificationCenter_MainActorMessage(_ r: Recorder) {
    func require0<T: NotificationCenter.MainActorMessage>(_ type: T.Type) {}
    require0(UIViewController.ShowDetailTargetDidChangeMessage.self)
    r.record("compiled", true)
}
