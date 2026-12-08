// SPDX-License-Identifier: Apache-2.0
// The unit classes Measurement is built on (docs/spec/Foundation/Measurement.md, "The units"):
// https://developer.apple.com/documentation/foundation/unit, .../dimension, .../unitconverter,
// .../unitconverterlinear, .../unitlength, .../unitmass, .../unitduration, .../unittemperature.
// The conformances are those each class page lists; `init(coder:)` and `copy(with:)` are the
// requirements of NSSecureCoding and NSCopying. The predefined units are the rows of the pages'
// tables, with the oracle's `km` for kilometers. What the pages leave open follows Apple's
// swift-corelibs-foundation (Sources/Foundation/Unit.swift): a unit is its own copy, a plain
// unit is equal to a unit of its symbol, a dimension also needs an equal converter, a linear
// converter is equal to one of its coefficient and constant, and every read of a predefined
// unit makes a new object.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSUnit)
open class Unit: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private let storedSymbol: String

    @objc
    open var symbol: String {
        storedSymbol
    }

    @objc
    public init(symbol: String) {
        storedSymbol = symbol
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Unit.init(coder:)")
    }

    /// A unit is immutable.
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Unit else {
            return false
        }
        return self === other || symbol == other.symbol
    }

    /// Of the symbol alone, which every pair of equal units shares.
    open override var hash: Int {
        symbol.hashValue
    }

    /// A new unit of `type` with `symbol`, by the Objective-C initializer of the class, which a
    /// subclass inherits like any method; the decoder of Measurement makes its unit this way.
    internal static func make<T: Unit>(_ type: T.Type, symbol: String) -> T {
        typealias Initializer = @convention(c) (UnsafeMutableRawPointer, Selector, NSString) -> UnsafeMutableRawPointer?
        return instantiate(type, #selector(Unit.init(symbol:))) { method, allocated, selector in
            unsafeBitCast(method, to: Initializer.self)(allocated, selector, symbol._bridgeToObjectiveC())
        }
    }

    /// Allocates an object of `type` and passes it to `initialize`, with the method of
    /// `selector`, which takes the allocated object and returns the initialized one (both
    /// owned, as Objective-C's alloc and init are).
    internal static func instantiate<T: Unit>(
        _ type: T.Type, _ selector: Selector,
        _ initialize: (IMP, UnsafeMutableRawPointer, Selector) -> UnsafeMutableRawPointer?
    ) -> T {
        typealias Allocator = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
        let alloc = sel_registerName("alloc")
        guard let allocator = class_getMethodImplementation(object_getClass(type), alloc),
              let method = class_getMethodImplementation(type, selector) else {
            fatalError("Measurement.init(from:): the unit class \(type) cannot be made")
        }
        let allocated = unsafeBitCast(allocator, to: Allocator.self)(type, alloc)
        guard let made = initialize(method, allocated, selector) else {
            fatalError("Measurement.init(from:): the initializer of \(type) returned nil")
        }
        return Unmanaged<T>.fromOpaque(made).takeRetainedValue()
    }
}

@objc(NSDimension)
open class Dimension: Unit, @unchecked Sendable {
    private let storedConverter: UnitConverter

    @objc
    open var converter: UnitConverter {
        storedConverter
    }

    @objc
    public init(symbol: String, converter: UnitConverter) {
        storedConverter = converter
        super.init(symbol: symbol)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Dimension.init(coder:)")
    }

    /// The page of the method requires every subclass to override it.
    @objc
    open class func baseUnit() -> Self {
        fatalError("Dimension.baseUnit(): a subclass of Dimension must override it")
    }

    /// The base unit of the class, whatever the subclass of it the receiver is; Measurement
    /// converts through it.
    internal class var baseDimension: Dimension {
        baseUnit()
    }

    /// `baseDimension` as the receiver's own class, which a subclass of a unit class is not.
    internal final class func baseOfOwnClass(_ member: String) -> Self {
        guard let base = baseDimension as? Self else {
            fatalError("\(member): the base unit is not of the subclass \(self)")
        }
        return base
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Dimension else {
            return false
        }
        return self === other || (super.isEqual(other) && converter.isEqual(other.converter))
    }

    /// A new dimension of `type`, as `make(_:symbol:)` makes a unit.
    internal static func make<T: Dimension>(_ type: T.Type, symbol: String, converter: UnitConverter) -> T {
        typealias Initializer = @convention(c) (UnsafeMutableRawPointer, Selector, NSString, UnitConverter) -> UnsafeMutableRawPointer?
        return instantiate(type, #selector(Dimension.init(symbol:converter:))) { method, allocated, selector in
            unsafeBitCast(method, to: Initializer.self)(allocated, selector, symbol._bridgeToObjectiveC(), converter)
        }
    }
}

@objc(NSUnitConverter)
open class UnitConverter: NSObject {
    /// The page requires a subclass to override both methods.
    @objc
    open func baseUnitValue(fromValue value: Double) -> Double {
        fatalError("UnitConverter.baseUnitValue(fromValue:): a subclass of UnitConverter must override it")
    }

    @objc
    open func value(fromBaseUnitValue baseUnitValue: Double) -> Double {
        fatalError("UnitConverter.value(fromBaseUnitValue:): a subclass of UnitConverter must override it")
    }
}

@objc(NSUnitConverterLinear)
open class UnitConverterLinear: UnitConverter, NSSecureCoding, @unchecked Sendable {
    private let storedCoefficient: Double
    private let storedConstant: Double

    @objc
    open var coefficient: Double {
        storedCoefficient
    }

    @objc
    open var constant: Double {
        storedConstant
    }

    @objc
    public convenience init(coefficient: Double) {
        self.init(coefficient: coefficient, constant: 0)
    }

    @objc
    public init(coefficient: Double, constant: Double) {
        storedCoefficient = coefficient
        storedConstant = constant
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("UnitConverterLinear.init(coder:)")
    }

    open override func baseUnitValue(fromValue value: Double) -> Double {
        value * coefficient + constant
    }

    open override func value(fromBaseUnitValue baseUnitValue: Double) -> Double {
        (baseUnitValue - constant) / coefficient
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UnitConverterLinear else {
            return false
        }
        return self === other || (coefficient == other.coefficient && constant == other.constant)
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(coefficient)
        hasher.combine(constant)
        return hasher.finalize()
    }
}

// UnitLength: tables of the class page.
@objc(NSUnitLength)
open class UnitLength: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass("UnitLength.baseUnit()")
    }

    internal override class var baseDimension: Dimension {
        meters
    }

    @objc open class var megameters: UnitLength { UnitLength(symbol: "Mm", converter: UnitConverterLinear(coefficient: 1e6)) }
    @objc open class var kilometers: UnitLength { UnitLength(symbol: "km", converter: UnitConverterLinear(coefficient: 1000)) }
    @objc open class var hectometers: UnitLength { UnitLength(symbol: "hm", converter: UnitConverterLinear(coefficient: 100)) }
    @objc open class var decameters: UnitLength { UnitLength(symbol: "dam", converter: UnitConverterLinear(coefficient: 10)) }
    @objc open class var meters: UnitLength { UnitLength(symbol: "m", converter: UnitConverterLinear(coefficient: 1)) }
    @objc open class var decimeters: UnitLength { UnitLength(symbol: "dm", converter: UnitConverterLinear(coefficient: 0.1)) }
    @objc open class var centimeters: UnitLength { UnitLength(symbol: "cm", converter: UnitConverterLinear(coefficient: 0.01)) }
    @objc open class var millimeters: UnitLength { UnitLength(symbol: "mm", converter: UnitConverterLinear(coefficient: 0.001)) }
    @objc open class var micrometers: UnitLength { UnitLength(symbol: "µm", converter: UnitConverterLinear(coefficient: 1e-6)) }
    @objc open class var nanometers: UnitLength { UnitLength(symbol: "nm", converter: UnitConverterLinear(coefficient: 1e-9)) }
    @objc open class var picometers: UnitLength { UnitLength(symbol: "pm", converter: UnitConverterLinear(coefficient: 1e-12)) }
    @objc open class var inches: UnitLength { UnitLength(symbol: "in", converter: UnitConverterLinear(coefficient: 0.0254)) }
    @objc open class var feet: UnitLength { UnitLength(symbol: "ft", converter: UnitConverterLinear(coefficient: 0.3048)) }
    @objc open class var yards: UnitLength { UnitLength(symbol: "yd", converter: UnitConverterLinear(coefficient: 0.9144)) }
    @objc open class var miles: UnitLength { UnitLength(symbol: "mi", converter: UnitConverterLinear(coefficient: 1609.34)) }
    @objc open class var scandinavianMiles: UnitLength { UnitLength(symbol: "smi", converter: UnitConverterLinear(coefficient: 10000)) }
    @objc open class var lightyears: UnitLength { UnitLength(symbol: "ly", converter: UnitConverterLinear(coefficient: 9.461e15)) }
    @objc open class var nauticalMiles: UnitLength { UnitLength(symbol: "NM", converter: UnitConverterLinear(coefficient: 1852)) }
    @objc open class var fathoms: UnitLength { UnitLength(symbol: "ftm", converter: UnitConverterLinear(coefficient: 1.8288)) }
    @objc open class var furlongs: UnitLength { UnitLength(symbol: "fur", converter: UnitConverterLinear(coefficient: 201.168)) }
    @objc open class var astronomicalUnits: UnitLength { UnitLength(symbol: "au", converter: UnitConverterLinear(coefficient: 1.496e11)) }
    @objc open class var parsecs: UnitLength { UnitLength(symbol: "pc", converter: UnitConverterLinear(coefficient: 3.086e16)) }
}

// UnitMass: tables of the class page.
@objc(NSUnitMass)
open class UnitMass: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass("UnitMass.baseUnit()")
    }

    internal override class var baseDimension: Dimension {
        kilograms
    }

    @objc open class var kilograms: UnitMass { UnitMass(symbol: "kg", converter: UnitConverterLinear(coefficient: 1)) }
    @objc open class var grams: UnitMass { UnitMass(symbol: "g", converter: UnitConverterLinear(coefficient: 0.001)) }
    @objc open class var decigrams: UnitMass { UnitMass(symbol: "dg", converter: UnitConverterLinear(coefficient: 0.0001)) }
    @objc open class var centigrams: UnitMass { UnitMass(symbol: "cg", converter: UnitConverterLinear(coefficient: 0.00001)) }
    @objc open class var milligrams: UnitMass { UnitMass(symbol: "mg", converter: UnitConverterLinear(coefficient: 1e-6)) }
    @objc open class var micrograms: UnitMass { UnitMass(symbol: "µg", converter: UnitConverterLinear(coefficient: 1e-9)) }
    @objc open class var nanograms: UnitMass { UnitMass(symbol: "ng", converter: UnitConverterLinear(coefficient: 1e-12)) }
    @objc open class var picograms: UnitMass { UnitMass(symbol: "pg", converter: UnitConverterLinear(coefficient: 1e-15)) }
    @objc open class var ounces: UnitMass { UnitMass(symbol: "oz", converter: UnitConverterLinear(coefficient: 0.0283495)) }
    @objc open class var pounds: UnitMass { UnitMass(symbol: "lb", converter: UnitConverterLinear(coefficient: 0.453592)) }
    @objc open class var stones: UnitMass { UnitMass(symbol: "st", converter: UnitConverterLinear(coefficient: 0.157473)) }
    @objc open class var metricTons: UnitMass { UnitMass(symbol: "t", converter: UnitConverterLinear(coefficient: 1000)) }
    @objc open class var shortTons: UnitMass { UnitMass(symbol: "ton", converter: UnitConverterLinear(coefficient: 907.185)) }
    @objc open class var carats: UnitMass { UnitMass(symbol: "ct", converter: UnitConverterLinear(coefficient: 0.0002)) }
    @objc open class var ouncesTroy: UnitMass { UnitMass(symbol: "oz t", converter: UnitConverterLinear(coefficient: 0.03110348)) }
    @objc open class var slugs: UnitMass { UnitMass(symbol: "slug", converter: UnitConverterLinear(coefficient: 14.5939)) }
}

// UnitDuration: tables of the class page.
@objc(NSUnitDuration)
open class UnitDuration: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass("UnitDuration.baseUnit()")
    }

    internal override class var baseDimension: Dimension {
        seconds
    }

    @objc open class var hours: UnitDuration { UnitDuration(symbol: "hr", converter: UnitConverterLinear(coefficient: 3600)) }
    @objc open class var minutes: UnitDuration { UnitDuration(symbol: "min", converter: UnitConverterLinear(coefficient: 60)) }
    @objc open class var seconds: UnitDuration { UnitDuration(symbol: "sec", converter: UnitConverterLinear(coefficient: 1)) }
    @objc open class var milliseconds: UnitDuration { nashiUnimplemented("UnitDuration.milliseconds") }
    @objc open class var microseconds: UnitDuration { nashiUnimplemented("UnitDuration.microseconds") }
    @objc open class var nanoseconds: UnitDuration { nashiUnimplemented("UnitDuration.nanoseconds") }
    @objc open class var picoseconds: UnitDuration { nashiUnimplemented("UnitDuration.picoseconds") }
}

// UnitTemperature: table of the class page; the converters have a constant.
@objc(NSUnitTemperature)
open class UnitTemperature: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass("UnitTemperature.baseUnit()")
    }

    internal override class var baseDimension: Dimension {
        kelvin
    }

    @objc open class var kelvin: UnitTemperature {
        UnitTemperature(symbol: "K", converter: UnitConverterLinear(coefficient: 1, constant: 0))
    }
    @objc open class var celsius: UnitTemperature {
        UnitTemperature(symbol: "°C", converter: UnitConverterLinear(coefficient: 1, constant: 273.15))
    }
    @objc open class var fahrenheit: UnitTemperature {
        UnitTemperature(symbol: "°F", converter: UnitConverterLinear(coefficient: 0.55555555555556, constant: 255.37222222222427))
    }
}
