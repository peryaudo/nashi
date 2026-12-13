// SPDX-License-Identifier: Apache-2.0
// The unit classes Measurement is built on (docs/spec/Foundation/Measurement.md, "The units"):
// https://developer.apple.com/documentation/foundation/unit, .../dimension, .../unitconverter,
// .../unitconverterlinear, .../unitlength, .../unitmass, .../unitduration, .../unittemperature.
// The conformances are those each class page lists; `init(coder:)` and `copy(with:)` are the
// requirements of NSSecureCoding and NSCopying. The predefined units are the rows of the pages'
// tables as the oracle records them (`units_table_*`, `units_duration_subsecond`), one object
// each (`units_class_property_identity`). A unit is equal to one of its own class and symbol, a
// dimension also needs an equal converter, a linear converter is equal to one of its coefficient
// and constant (`equal_length_mass_same_symbol`, `equal_length_same_symbol_other_coefficient`);
// a unit is its own copy, as Apple's swift-corelibs-foundation (Sources/Foundation/Unit.swift).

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
        guard let symbol = coder.decodeObject(of: NSString.self, forKey: "NS.symbol") else { return nil }
        storedSymbol = symbol as String
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md D2 (NSSecureCoding).
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        coder.encode(symbol, forKey: "NS.symbol")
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
        return self === other || (type(of: self) == type(of: other) && symbol == other.symbol)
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
        guard let converter = coder.decodeObject(of: UnitConverterLinear.self, forKey: "NS.converter") else { return nil }
        storedConverter = converter
        super.init(coder: coder)
    }

    open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(converter, forKey: "NS.converter")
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

    /// `baseDimension` typed as the receiver: for a user subclass of a unit class it is still the
    /// unit class's own object, as Objective-C returns it (`unit_base_unit_subclass`).
    internal final class func baseOfOwnClass() -> Self {
        unsafeDowncast(baseDimension, to: self)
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
        storedCoefficient = coder.decodeDouble(forKey: "NS.coefficient")
        storedConstant = coder.decodeDouble(forKey: "NS.constant")
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md D2 (NSSecureCoding).
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        coder.encode(coefficient, forKey: "NS.coefficient")
        coder.encode(constant, forKey: "NS.constant")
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
        baseOfOwnClass()
    }

    internal override class var baseDimension: Dimension {
        meters
    }

    @objc open class var megameters: UnitLength { Predefined.megameters }
    @objc open class var kilometers: UnitLength { Predefined.kilometers }
    @objc open class var hectometers: UnitLength { Predefined.hectometers }
    @objc open class var decameters: UnitLength { Predefined.decameters }
    @objc open class var meters: UnitLength { Predefined.meters }
    @objc open class var decimeters: UnitLength { Predefined.decimeters }
    @objc open class var centimeters: UnitLength { Predefined.centimeters }
    @objc open class var millimeters: UnitLength { Predefined.millimeters }
    @objc open class var micrometers: UnitLength { Predefined.micrometers }
    @objc open class var nanometers: UnitLength { Predefined.nanometers }
    @objc open class var picometers: UnitLength { Predefined.picometers }
    @objc open class var inches: UnitLength { Predefined.inches }
    @objc open class var feet: UnitLength { Predefined.feet }
    @objc open class var yards: UnitLength { Predefined.yards }
    @objc open class var miles: UnitLength { Predefined.miles }
    @objc open class var scandinavianMiles: UnitLength { Predefined.scandinavianMiles }
    @objc open class var lightyears: UnitLength { Predefined.lightyears }
    @objc open class var nauticalMiles: UnitLength { Predefined.nauticalMiles }
    @objc open class var fathoms: UnitLength { Predefined.fathoms }
    @objc open class var furlongs: UnitLength { Predefined.furlongs }
    @objc open class var astronomicalUnits: UnitLength { Predefined.astronomicalUnits }
    @objc open class var parsecs: UnitLength { Predefined.parsecs }

    private enum Predefined {
        static let megameters = UnitLength(symbol: "Mm", converter: UnitConverterLinear(coefficient: 1e6))
        static let kilometers = UnitLength(symbol: "km", converter: UnitConverterLinear(coefficient: 1000))
        static let hectometers = UnitLength(symbol: "hm", converter: UnitConverterLinear(coefficient: 100))
        static let decameters = UnitLength(symbol: "dam", converter: UnitConverterLinear(coefficient: 10))
        static let meters = UnitLength(symbol: "m", converter: UnitConverterLinear(coefficient: 1))
        static let decimeters = UnitLength(symbol: "dm", converter: UnitConverterLinear(coefficient: 0.1))
        static let centimeters = UnitLength(symbol: "cm", converter: UnitConverterLinear(coefficient: 0.01))
        static let millimeters = UnitLength(symbol: "mm", converter: UnitConverterLinear(coefficient: 0.001))
        static let micrometers = UnitLength(symbol: "µm", converter: UnitConverterLinear(coefficient: 1e-6))
        static let nanometers = UnitLength(symbol: "nm", converter: UnitConverterLinear(coefficient: 1e-9))
        static let picometers = UnitLength(symbol: "pm", converter: UnitConverterLinear(coefficient: 1e-12))
        static let inches = UnitLength(symbol: "in", converter: UnitConverterLinear(coefficient: 0.0254))
        static let feet = UnitLength(symbol: "ft", converter: UnitConverterLinear(coefficient: 0.3048))
        static let yards = UnitLength(symbol: "yd", converter: UnitConverterLinear(coefficient: 0.9144))
        static let miles = UnitLength(symbol: "mi", converter: UnitConverterLinear(coefficient: 1609.344))
        static let scandinavianMiles = UnitLength(symbol: "smi", converter: UnitConverterLinear(coefficient: 10000))
        static let lightyears = UnitLength(symbol: "ly", converter: UnitConverterLinear(coefficient: 9460730472580800))
        static let nauticalMiles = UnitLength(symbol: "NM", converter: UnitConverterLinear(coefficient: 1852))
        static let fathoms = UnitLength(symbol: "ftm", converter: UnitConverterLinear(coefficient: 1.8288))
        static let furlongs = UnitLength(symbol: "fur", converter: UnitConverterLinear(coefficient: 201.168))
        static let astronomicalUnits = UnitLength(symbol: "ua", converter: UnitConverterLinear(coefficient: 149597870700))
        static let parsecs = UnitLength(symbol: "pc", converter: UnitConverterLinear(coefficient: 3.085677581491367e16))
    }
}

// UnitMass: tables of the class page.
@objc(NSUnitMass)
open class UnitMass: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass()
    }

    internal override class var baseDimension: Dimension {
        kilograms
    }

    @objc open class var kilograms: UnitMass { Predefined.kilograms }
    @objc open class var grams: UnitMass { Predefined.grams }
    @objc open class var decigrams: UnitMass { Predefined.decigrams }
    @objc open class var centigrams: UnitMass { Predefined.centigrams }
    @objc open class var milligrams: UnitMass { Predefined.milligrams }
    @objc open class var micrograms: UnitMass { Predefined.micrograms }
    @objc open class var nanograms: UnitMass { Predefined.nanograms }
    @objc open class var picograms: UnitMass { Predefined.picograms }
    @objc open class var ounces: UnitMass { Predefined.ounces }
    @objc open class var pounds: UnitMass { Predefined.pounds }
    @objc open class var stones: UnitMass { Predefined.stones }
    @objc open class var metricTons: UnitMass { Predefined.metricTons }
    @objc open class var shortTons: UnitMass { Predefined.shortTons }
    @objc open class var carats: UnitMass { Predefined.carats }
    @objc open class var ouncesTroy: UnitMass { Predefined.ouncesTroy }
    @objc open class var slugs: UnitMass { Predefined.slugs }

    private enum Predefined {
        static let kilograms = UnitMass(symbol: "kg", converter: UnitConverterLinear(coefficient: 1))
        static let grams = UnitMass(symbol: "g", converter: UnitConverterLinear(coefficient: 0.001))
        static let decigrams = UnitMass(symbol: "dg", converter: UnitConverterLinear(coefficient: 0.0001))
        static let centigrams = UnitMass(symbol: "cg", converter: UnitConverterLinear(coefficient: 0.00001))
        static let milligrams = UnitMass(symbol: "mg", converter: UnitConverterLinear(coefficient: 1e-6))
        static let micrograms = UnitMass(symbol: "µg", converter: UnitConverterLinear(coefficient: 1e-9))
        static let nanograms = UnitMass(symbol: "ng", converter: UnitConverterLinear(coefficient: 1e-12))
        static let picograms = UnitMass(symbol: "pg", converter: UnitConverterLinear(coefficient: 1e-15))
        static let ounces = UnitMass(symbol: "oz", converter: UnitConverterLinear(coefficient: 0.0283495))
        static let pounds = UnitMass(symbol: "lb", converter: UnitConverterLinear(coefficient: 0.453592))
        static let stones = UnitMass(symbol: "st", converter: UnitConverterLinear(coefficient: 6.35029))
        static let metricTons = UnitMass(symbol: "t", converter: UnitConverterLinear(coefficient: 1000))
        static let shortTons = UnitMass(symbol: "ton", converter: UnitConverterLinear(coefficient: 907.185))
        static let carats = UnitMass(symbol: "ct", converter: UnitConverterLinear(coefficient: 0.0002))
        static let ouncesTroy = UnitMass(symbol: "oz t", converter: UnitConverterLinear(coefficient: 0.03110348))
        static let slugs = UnitMass(symbol: "slug", converter: UnitConverterLinear(coefficient: 14.5939))
    }
}

// UnitDuration: tables of the class page.
@objc(NSUnitDuration)
open class UnitDuration: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass()
    }

    internal override class var baseDimension: Dimension {
        seconds
    }

    @objc open class var hours: UnitDuration { Predefined.hours }
    @objc open class var minutes: UnitDuration { Predefined.minutes }
    @objc open class var seconds: UnitDuration { Predefined.seconds }
    @objc open class var milliseconds: UnitDuration { Predefined.milliseconds }
    @objc open class var microseconds: UnitDuration { Predefined.microseconds }
    @objc open class var nanoseconds: UnitDuration { Predefined.nanoseconds }
    @objc open class var picoseconds: UnitDuration { Predefined.picoseconds }

    private enum Predefined {
        static let hours = UnitDuration(symbol: "hr", converter: UnitConverterLinear(coefficient: 3600))
        static let minutes = UnitDuration(symbol: "min", converter: UnitConverterLinear(coefficient: 60))
        static let seconds = UnitDuration(symbol: "s", converter: UnitConverterLinear(coefficient: 1))
        static let milliseconds = UnitDuration(symbol: "ms", converter: UnitConverterLinear(coefficient: 0.001))
        static let microseconds = UnitDuration(symbol: "µs", converter: UnitConverterLinear(coefficient: 1e-6))
        static let nanoseconds = UnitDuration(symbol: "ns", converter: UnitConverterLinear(coefficient: 1e-9))
        static let picoseconds = UnitDuration(symbol: "ps", converter: UnitConverterLinear(coefficient: 1e-12))
    }
}

// UnitTemperature: table of the class page; the converters have a constant.
@objc(NSUnitTemperature)
open class UnitTemperature: Dimension, @unchecked Sendable {
    open override class func baseUnit() -> Self {
        baseOfOwnClass()
    }

    internal override class var baseDimension: Dimension {
        kelvin
    }

    @objc open class var kelvin: UnitTemperature { Predefined.kelvin }
    @objc open class var celsius: UnitTemperature { Predefined.celsius }
    @objc open class var fahrenheit: UnitTemperature { Predefined.fahrenheit }

    private enum Predefined {
        static let kelvin = UnitTemperature(symbol: "K", converter: UnitConverterLinear(coefficient: 1, constant: 0))
        static let celsius = UnitTemperature(symbol: "°C", converter: UnitConverterLinear(coefficient: 1, constant: 273.15))
        static let fahrenheit = UnitTemperature(
            symbol: "°F", converter: UnitConverterLinear(coefficient: 0.55555555555556, constant: 255.37222222222427))
    }
}
