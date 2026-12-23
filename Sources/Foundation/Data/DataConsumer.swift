// SPDX-License-Identifier: Apache-2.0

// The data consumer that writes to mutable data, declared here because CoreGraphics lies below
// NSMutableData (docs/spec/CoreGraphics/LayersAndConsumers.md).
public import CoreGraphics
internal import NashiRuntime

public typealias CFMutableData = NSMutableData

extension CGDataConsumer {
    public convenience init?(data: CFMutableData) { nashiUnimplemented("CGDataConsumer.init(data:)") }
}
