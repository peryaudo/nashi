// SPDX-License-Identifier: Apache-2.0
// The unit classes Measurement is built on (docs/spec/Foundation/Measurement.md, "The units"):
// https://developer.apple.com/documentation/foundation/unit, .../dimension, .../unitconverter,
// .../unitconverterlinear, .../unitlength, .../unitmass, .../unitduration, .../unittemperature.
// The conformances are those each class page lists; `init(coder:)` and `copy(with:)` are the
// requirements of NSSecureCoding and NSCopying.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSUnit)
open class Unit: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    @objc
    open var symbol: String {
        nashiUnimplemented("Unit.symbol")
    }

    @objc
    public init(symbol: String) {
        nashiUnimplemented("Unit.init(symbol:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Unit.init(coder:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("Unit.copy(with:)")
    }

    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("Unit.isEqual(_:)")
    }

    open override var hash: Int {
        nashiUnimplemented("Unit.hash")
    }
}

@objc(NSDimension)
open class Dimension: Unit {
    @objc
    open var converter: UnitConverter {
        nashiUnimplemented("Dimension.converter")
    }

    @objc
    public init(symbol: String, converter: UnitConverter) {
        nashiUnimplemented("Dimension.init(symbol:converter:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Dimension.init(coder:)")
    }

    @objc
    open class func baseUnit() -> Self {
        nashiUnimplemented("Dimension.baseUnit()")
    }
}

@objc(NSUnitConverter)
open class UnitConverter: NSObject {
    @objc
    open func baseUnitValue(fromValue value: Double) -> Double {
        nashiUnimplemented("UnitConverter.baseUnitValue(fromValue:)")
    }

    @objc
    open func value(fromBaseUnitValue baseUnitValue: Double) -> Double {
        nashiUnimplemented("UnitConverter.value(fromBaseUnitValue:)")
    }
}

@objc(NSUnitConverterLinear)
open class UnitConverterLinear: UnitConverter, NSSecureCoding, @unchecked Sendable {
    @objc
    open var coefficient: Double {
        nashiUnimplemented("UnitConverterLinear.coefficient")
    }

    @objc
    open var constant: Double {
        nashiUnimplemented("UnitConverterLinear.constant")
    }

    @objc
    public convenience init(coefficient: Double) {
        nashiUnimplemented("UnitConverterLinear.init(coefficient:)")
    }

    @objc
    public init(coefficient: Double, constant: Double) {
        nashiUnimplemented("UnitConverterLinear.init(coefficient:constant:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("UnitConverterLinear.init(coder:)")
    }

    open override func baseUnitValue(fromValue value: Double) -> Double {
        nashiUnimplemented("UnitConverterLinear.baseUnitValue(fromValue:)")
    }

    open override func value(fromBaseUnitValue baseUnitValue: Double) -> Double {
        nashiUnimplemented("UnitConverterLinear.value(fromBaseUnitValue:)")
    }
}

@objc(NSUnitLength)
open class UnitLength: Dimension {
    open override class func baseUnit() -> Self {
        nashiUnimplemented("UnitLength.baseUnit()")
    }

    @objc open class var megameters: UnitLength { nashiUnimplemented("UnitLength.megameters") }
    @objc open class var kilometers: UnitLength { nashiUnimplemented("UnitLength.kilometers") }
    @objc open class var hectometers: UnitLength { nashiUnimplemented("UnitLength.hectometers") }
    @objc open class var decameters: UnitLength { nashiUnimplemented("UnitLength.decameters") }
    @objc open class var meters: UnitLength { nashiUnimplemented("UnitLength.meters") }
    @objc open class var decimeters: UnitLength { nashiUnimplemented("UnitLength.decimeters") }
    @objc open class var centimeters: UnitLength { nashiUnimplemented("UnitLength.centimeters") }
    @objc open class var millimeters: UnitLength { nashiUnimplemented("UnitLength.millimeters") }
    @objc open class var micrometers: UnitLength { nashiUnimplemented("UnitLength.micrometers") }
    @objc open class var nanometers: UnitLength { nashiUnimplemented("UnitLength.nanometers") }
    @objc open class var picometers: UnitLength { nashiUnimplemented("UnitLength.picometers") }
    @objc open class var inches: UnitLength { nashiUnimplemented("UnitLength.inches") }
    @objc open class var feet: UnitLength { nashiUnimplemented("UnitLength.feet") }
    @objc open class var yards: UnitLength { nashiUnimplemented("UnitLength.yards") }
    @objc open class var miles: UnitLength { nashiUnimplemented("UnitLength.miles") }
    @objc open class var scandinavianMiles: UnitLength { nashiUnimplemented("UnitLength.scandinavianMiles") }
    @objc open class var lightyears: UnitLength { nashiUnimplemented("UnitLength.lightyears") }
    @objc open class var nauticalMiles: UnitLength { nashiUnimplemented("UnitLength.nauticalMiles") }
    @objc open class var fathoms: UnitLength { nashiUnimplemented("UnitLength.fathoms") }
    @objc open class var furlongs: UnitLength { nashiUnimplemented("UnitLength.furlongs") }
    @objc open class var astronomicalUnits: UnitLength { nashiUnimplemented("UnitLength.astronomicalUnits") }
    @objc open class var parsecs: UnitLength { nashiUnimplemented("UnitLength.parsecs") }
}

@objc(NSUnitMass)
open class UnitMass: Dimension {
    open override class func baseUnit() -> Self {
        nashiUnimplemented("UnitMass.baseUnit()")
    }

    @objc open class var kilograms: UnitMass { nashiUnimplemented("UnitMass.kilograms") }
    @objc open class var grams: UnitMass { nashiUnimplemented("UnitMass.grams") }
    @objc open class var decigrams: UnitMass { nashiUnimplemented("UnitMass.decigrams") }
    @objc open class var centigrams: UnitMass { nashiUnimplemented("UnitMass.centigrams") }
    @objc open class var milligrams: UnitMass { nashiUnimplemented("UnitMass.milligrams") }
    @objc open class var micrograms: UnitMass { nashiUnimplemented("UnitMass.micrograms") }
    @objc open class var nanograms: UnitMass { nashiUnimplemented("UnitMass.nanograms") }
    @objc open class var picograms: UnitMass { nashiUnimplemented("UnitMass.picograms") }
    @objc open class var ounces: UnitMass { nashiUnimplemented("UnitMass.ounces") }
    @objc open class var pounds: UnitMass { nashiUnimplemented("UnitMass.pounds") }
    @objc open class var stones: UnitMass { nashiUnimplemented("UnitMass.stones") }
    @objc open class var metricTons: UnitMass { nashiUnimplemented("UnitMass.metricTons") }
    @objc open class var shortTons: UnitMass { nashiUnimplemented("UnitMass.shortTons") }
    @objc open class var carats: UnitMass { nashiUnimplemented("UnitMass.carats") }
    @objc open class var ouncesTroy: UnitMass { nashiUnimplemented("UnitMass.ouncesTroy") }
    @objc open class var slugs: UnitMass { nashiUnimplemented("UnitMass.slugs") }
}

@objc(NSUnitDuration)
open class UnitDuration: Dimension {
    open override class func baseUnit() -> Self {
        nashiUnimplemented("UnitDuration.baseUnit()")
    }

    @objc open class var hours: UnitDuration { nashiUnimplemented("UnitDuration.hours") }
    @objc open class var minutes: UnitDuration { nashiUnimplemented("UnitDuration.minutes") }
    @objc open class var seconds: UnitDuration { nashiUnimplemented("UnitDuration.seconds") }
    @objc open class var milliseconds: UnitDuration { nashiUnimplemented("UnitDuration.milliseconds") }
    @objc open class var microseconds: UnitDuration { nashiUnimplemented("UnitDuration.microseconds") }
    @objc open class var nanoseconds: UnitDuration { nashiUnimplemented("UnitDuration.nanoseconds") }
    @objc open class var picoseconds: UnitDuration { nashiUnimplemented("UnitDuration.picoseconds") }
}

@objc(NSUnitTemperature)
open class UnitTemperature: Dimension {
    open override class func baseUnit() -> Self {
        nashiUnimplemented("UnitTemperature.baseUnit()")
    }

    @objc open class var kelvin: UnitTemperature { nashiUnimplemented("UnitTemperature.kelvin") }
    @objc open class var celsius: UnitTemperature { nashiUnimplemented("UnitTemperature.celsius") }
    @objc open class var fahrenheit: UnitTemperature { nashiUnimplemented("UnitTemperature.fahrenheit") }
}
