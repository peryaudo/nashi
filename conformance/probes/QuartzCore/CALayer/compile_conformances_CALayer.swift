// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func requireLayerConformances<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol>(_: T.Type) {}

func probe_QuartzCore_CALayer_compile_conformances_CALayer(_ r: Recorder) {
    requireLayerConformances(CALayer.self)
    r.record("compiled", true)
}
