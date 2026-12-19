// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_class_names(_ r: Recorder) {
    r.record("swift", [String(reflecting: UIView.self), String(reflecting: UIWindow.self), String(reflecting: UIResponder.self)])
    r.record("objc", [NSStringFromClass(UIView.self), NSStringFromClass(UIWindow.self), NSStringFromClass(UIResponder.self)])
    r.record("superclass", UIView.superclass() == UIResponder.self)
}
