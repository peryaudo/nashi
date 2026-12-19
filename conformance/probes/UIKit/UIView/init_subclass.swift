// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class InitializerWatcherInitsubclass: UIView {
    static var reads = 0
    var argument = CGRect.zero
    override class var layerClass: AnyClass {
        reads += 1
        return CALayer.self
    }
    override init(frame: CGRect) {
        argument = frame
        super.init(frame: frame)
    }
    required init?(coder: NSCoder) { fatalError("Only frame initialization is exercised") }
}

@MainActor
func probe_UIKit_UIView_init_subclass(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let v = InitializerWatcherInitsubclass()
    r.record("argument",rectValues(v.argument))
    r.record("frame",rectValues(v.frame))
    r.record("layerClassReads",InitializerWatcherInitsubclass.reads)
    InitializerWatcherInitsubclass.reads = 0
}
