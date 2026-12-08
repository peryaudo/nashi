// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsmeasurement: the class Measurement
// bridges to (docs/spec/Foundation/Measurement.md, "Bridging"). Only the members the bridge
// needs are declared; the conversion and arithmetic methods of the page are not yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSMeasurement)
open class NSMeasurement: NSObject, NSCopying, NSSecureCoding {
    @objc
    open var unit: Unit {
        nashiUnimplemented("NSMeasurement.unit")
    }

    @objc
    open var doubleValue: Double {
        nashiUnimplemented("NSMeasurement.doubleValue")
    }

    @objc
    public init(doubleValue: Double, unit: Unit) {
        nashiUnimplemented("NSMeasurement.init(doubleValue:unit:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSMeasurement.init(coder:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSMeasurement.copy(with:)")
    }
}
