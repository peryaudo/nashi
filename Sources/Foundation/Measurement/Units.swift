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
    private enum ArchivedSymbol {
        case text(String)
        case number(NSNumber)
    }

    private let storedSymbol: ArchivedSymbol

    @objc
    open var symbol: String {
        guard case let .text(text) = storedSymbol else {
            preconditionFailure("Unit.symbol: the archived symbol must be a string")
        }
        return text
    }

    @objc
    public init(symbol: String) {
        storedSymbol = .text(symbol)
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        let symbol = coder.decodeObject(of: [NSString.self, NSNumber.self], forKey: "NS.symbol")
        switch symbol {
        case let string as NSString:
            storedSymbol = .text(string as String)
        case let number as NSNumber:
            storedSymbol = .number(number)
        default:
            return nil
        }
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md D2 (NSSecureCoding).
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        switch storedSymbol {
        case .text:
            coder.encode(symbol, forKey: "NS.symbol")
        case let .number(number):
            coder.encode(number, forKey: "NS.symbol")
        }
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
        return self === other || (equalityClass == other.equalityClass && symbol == other.symbol)
    }

    fileprivate var equalityClass: Unit.Type { type(of: self) }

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
    // docs/spec/Foundation/Measurement.md U5 and NSCoding.md Y15.
    open override class var supportsSecureCoding: Bool { true }

    private let storedConverter: UnitConverter
    private let archiveSpecifier: Int

    @objc
    open var converter: UnitConverter {
        storedConverter
    }

    @objc
    public init(symbol: String, converter: UnitConverter) {
        storedConverter = converter
        archiveSpecifier = -1
        super.init(symbol: symbol)
    }

    internal init(symbol: String, converter: UnitConverter, archiveSpecifier: Int) {
        storedConverter = converter
        self.archiveSpecifier = archiveSpecifier
        super.init(symbol: symbol)
    }

    internal convenience init(symbol: String, coefficient: Double, constant: Double = 0, specifier: Int) {
        self.init(symbol: symbol, converter: UnitConverterLinear(coefficient: coefficient, constant: constant), archiveSpecifier: specifier)
        super.init(symbol: symbol)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let converter = coder.decodeObject(of: UnitConverterLinear.self, forKey: "NS.converter") else { return nil }
        storedConverter = converter
        archiveSpecifier = coder.decodeInteger(forKey: "NS.specifier")
        // Measurement.md U10. An unreadable integer specifier is a missing value.
        if let error = coder.error as? NSError,
           error.domain == NSCocoaErrorDomain, error.code == NSCoderReadCorruptError {
            coder.failWithError(codingError(NSCoderValueNotFoundError))
            return nil
        }
        super.init(coder: coder)
    }

    open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(converter, forKey: "NS.converter")
        coder.encode(archiveSpecifier, forKey: "NS.specifier")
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

// The oracle compiler rejects Sendable for the converter hierarchy (Measurement memo, Conformances).
@available(*, unavailable)
extension UnitConverter: @unchecked Sendable {}

@objc(NSUnitConverterLinear)
open class UnitConverterLinear: UnitConverter, NSSecureCoding {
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
        constant.addingProduct(value, coefficient)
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
    // docs/spec/Foundation/Measurement.md U5 and NSCoding.md Y15.
    open override class var supportsSecureCoding: Bool { true }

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
        static let megameters = PredefinedLength(symbol: "Mm", converter: UnitConverterLinear(coefficient: 1e6), archiveSpecifier: -1)
        static let kilometers = PredefinedLength(symbol: "km", converter: UnitConverterLinear(coefficient: 1000), archiveSpecifier: 1282)
        static let hectometers = PredefinedLength(symbol: "hm", converter: UnitConverterLinear(coefficient: 100), archiveSpecifier: -1)
        static let decameters = PredefinedLength(symbol: "dam", converter: UnitConverterLinear(coefficient: 10), archiveSpecifier: -1)
        static let meters = PredefinedLength(symbol: "m", converter: UnitConverterLinear(coefficient: 1), archiveSpecifier: 1280)
        static let decimeters = PredefinedLength(symbol: "dm", converter: UnitConverterLinear(coefficient: 0.1), archiveSpecifier: 1290)
        static let centimeters = PredefinedLength(symbol: "cm", converter: UnitConverterLinear(coefficient: 0.01), archiveSpecifier: 1281)
        static let millimeters = PredefinedLength(symbol: "mm", converter: UnitConverterLinear(coefficient: 0.001), archiveSpecifier: 1283)
        static let micrometers = PredefinedLength(symbol: "µm", converter: UnitConverterLinear(coefficient: 1e-6), archiveSpecifier: 1291)
        static let nanometers = PredefinedLength(symbol: "nm", converter: UnitConverterLinear(coefficient: 1e-9), archiveSpecifier: 1292)
        static let picometers = PredefinedLength(symbol: "pm", converter: UnitConverterLinear(coefficient: 1e-12), archiveSpecifier: 1284)
        static let inches = PredefinedLength(symbol: "in", converter: UnitConverterLinear(coefficient: 0.0254), archiveSpecifier: 1286)
        static let feet = PredefinedLength(symbol: "ft", converter: UnitConverterLinear(coefficient: 0.3048), archiveSpecifier: 1285)
        static let yards = PredefinedLength(symbol: "yd", converter: UnitConverterLinear(coefficient: 0.9144), archiveSpecifier: 1288)
        static let miles = PredefinedLength(symbol: "mi", converter: UnitConverterLinear(coefficient: 1609.344), archiveSpecifier: 1287)
        static let scandinavianMiles = PredefinedLength(symbol: "smi", converter: UnitConverterLinear(coefficient: 10000), archiveSpecifier: 1298)
        static let lightyears = PredefinedLength(symbol: "ly", converter: UnitConverterLinear(coefficient: 9460730472580800), archiveSpecifier: 1289)
        static let nauticalMiles = PredefinedLength(symbol: "NM", converter: UnitConverterLinear(coefficient: 1852), archiveSpecifier: 1293)
        static let fathoms = PredefinedLength(symbol: "ftm", converter: UnitConverterLinear(coefficient: 1.8288), archiveSpecifier: 1294)
        static let furlongs = PredefinedLength(symbol: "fur", converter: UnitConverterLinear(coefficient: 201.168), archiveSpecifier: 1295)
        static let astronomicalUnits = PredefinedLength(symbol: "ua", converter: UnitConverterLinear(coefficient: 149597870700), archiveSpecifier: 1296)
        static let parsecs = PredefinedLength(symbol: "pc", converter: UnitConverterLinear(coefficient: 3.085677581491367e16), archiveSpecifier: 1297)
    }
}

// UnitMass: tables of the class page.
@objc(NSUnitMass)
open class UnitMass: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/Measurement.md U3 and NSCoding.md Y15.
    open override class var supportsSecureCoding: Bool { true }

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
        static let kilograms = PredefinedMass(symbol: "kg", converter: UnitConverterLinear(coefficient: 1), archiveSpecifier: 1537)
        static let grams = PredefinedMass(symbol: "g", converter: UnitConverterLinear(coefficient: 0.001), archiveSpecifier: 1536)
        static let decigrams = PredefinedMass(symbol: "dg", converter: UnitConverterLinear(coefficient: 0.0001), archiveSpecifier: -1)
        static let centigrams = PredefinedMass(symbol: "cg", converter: UnitConverterLinear(coefficient: 0.00001), archiveSpecifier: -1)
        static let milligrams = PredefinedMass(symbol: "mg", converter: UnitConverterLinear(coefficient: 1e-6), archiveSpecifier: 1542)
        static let micrograms = PredefinedMass(symbol: "µg", converter: UnitConverterLinear(coefficient: 1e-9), archiveSpecifier: 1541)
        static let nanograms = PredefinedMass(symbol: "ng", converter: UnitConverterLinear(coefficient: 1e-12), archiveSpecifier: -1)
        static let picograms = PredefinedMass(symbol: "pg", converter: UnitConverterLinear(coefficient: 1e-15), archiveSpecifier: -1)
        static let ounces = PredefinedMass(symbol: "oz", converter: UnitConverterLinear(coefficient: 0.0283495), archiveSpecifier: 1538)
        static let pounds = PredefinedMass(symbol: "lb", converter: UnitConverterLinear(coefficient: 0.453592), archiveSpecifier: 1539)
        static let stones = PredefinedMass(symbol: "st", converter: UnitConverterLinear(coefficient: 6.35029), archiveSpecifier: 1540)
        static let metricTons = PredefinedMass(symbol: "t", converter: UnitConverterLinear(coefficient: 1000), archiveSpecifier: 1543)
        static let shortTons = PredefinedMass(symbol: "ton", converter: UnitConverterLinear(coefficient: 907.185), archiveSpecifier: 1544)
        static let carats = PredefinedMass(symbol: "ct", converter: UnitConverterLinear(coefficient: 0.0002), archiveSpecifier: 1545)
        static let ouncesTroy = PredefinedMass(symbol: "oz t", converter: UnitConverterLinear(coefficient: 0.03110348), archiveSpecifier: 1546)
        static let slugs = PredefinedMass(symbol: "slug", converter: UnitConverterLinear(coefficient: 14.5939), archiveSpecifier: -1)
    }
}

// UnitDuration: tables of the class page.
@objc(NSUnitDuration)
open class UnitDuration: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/Measurement.md U3 and NSCoding.md Y15.
    open override class var supportsSecureCoding: Bool { true }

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
        static let hours = PredefinedDuration(symbol: "hr", converter: UnitConverterLinear(coefficient: 3600), archiveSpecifier: 1028)
        static let minutes = PredefinedDuration(symbol: "min", converter: UnitConverterLinear(coefficient: 60), archiveSpecifier: 1029)
        static let seconds = PredefinedDuration(symbol: "s", converter: UnitConverterLinear(coefficient: 1), archiveSpecifier: 1030)
        static let milliseconds = PredefinedDuration(symbol: "ms", converter: UnitConverterLinear(coefficient: 0.001), archiveSpecifier: 1031)
        static let microseconds = PredefinedDuration(symbol: "µs", converter: UnitConverterLinear(coefficient: 1e-6), archiveSpecifier: 1032)
        static let nanoseconds = PredefinedDuration(symbol: "ns", converter: UnitConverterLinear(coefficient: 1e-9), archiveSpecifier: 1033)
        static let picoseconds = PredefinedDuration(symbol: "ps", converter: UnitConverterLinear(coefficient: 1e-12), archiveSpecifier: -1)
    }
}

// UnitTemperature: table of the class page; the converters have a constant.
@objc(NSUnitTemperature)
open class UnitTemperature: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/Measurement.md U5 and NSCoding.md Y15.
    open override class var supportsSecureCoding: Bool { true }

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
        static let kelvin = PredefinedTemperature(symbol: "K", converter: UnitConverterLinear(coefficient: 1, constant: 0), archiveSpecifier: 2562)
        static let celsius = PredefinedTemperature(symbol: "°C", converter: UnitConverterLinear(coefficient: 1, constant: 273.15), archiveSpecifier: 2560)
        static let fahrenheit = PredefinedTemperature(
            symbol: "°F", converter: UnitConverterLinear(coefficient: 0.55555555555556, constant: 255.37222222222427), archiveSpecifier: 2561)
    }
}

// Measurement.md U3. A predefined unit archives under its public unit class.
private final class PredefinedLength: UnitLength, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
    fileprivate override var equalityClass: Unit.Type { UnitLength.self }
    override var classForKeyedArchiver: AnyClass? { UnitLength.self }
}

private final class PredefinedMass: UnitMass, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
    fileprivate override var equalityClass: Unit.Type { UnitMass.self }
    override var classForKeyedArchiver: AnyClass? { UnitMass.self }
}

private final class PredefinedDuration: UnitDuration, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
    fileprivate override var equalityClass: Unit.Type { UnitDuration.self }
    override var classForKeyedArchiver: AnyClass? { UnitDuration.self }
}

private final class PredefinedTemperature: UnitTemperature, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
    fileprivate override var equalityClass: Unit.Type { UnitTemperature.self }
    override var classForKeyedArchiver: AnyClass? { UnitTemperature.self }
}

// NSCoding.md Y10. Each of these dimensions has a linear base converter.
@objc(NSUnitAngle)
open class UnitAngle: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitAngle(symbol: "°", coefficient: 1, specifier: 256)
    @objc open class var degrees: UnitAngle { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { degrees }
}

@objc(NSUnitArea)
open class UnitArea: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitArea(symbol: "m²", coefficient: 1, specifier: 512)
    @objc open class var squareMeters: UnitArea { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { squareMeters }
}

@objc(NSUnitEnergy)
open class UnitEnergy: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitEnergy(symbol: "J", coefficient: 1, specifier: 3074)
    @objc open class var joules: UnitEnergy { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { joules }
}

@objc(NSUnitFrequency)
open class UnitFrequency: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitFrequency(symbol: "Hz", coefficient: 1, specifier: 4096)
    @objc open class var hertz: UnitFrequency { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { hertz }
}

@objc(NSUnitPower)
open class UnitPower: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitPower(symbol: "W", coefficient: 1, specifier: 1792)
    @objc open class var watts: UnitPower { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { watts }
}

@objc(NSUnitPressure)
open class UnitPressure: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitPressure(symbol: "N/m²", coefficient: 1, specifier: -1)
    @objc open class var newtonsPerMetersSquared: UnitPressure { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { newtonsPerMetersSquared }
}

@objc(NSUnitSpeed)
open class UnitSpeed: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitSpeed(symbol: "m/s", coefficient: 1, specifier: 2304)
    @objc open class var metersPerSecond: UnitSpeed { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { metersPerSecond }
}

@objc(NSUnitVolume)
open class UnitVolume: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The dimension class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private static let base = UnitVolume(symbol: "L", coefficient: 1, specifier: 2816)
    @objc open class var liters: UnitVolume { base }

    open override class func baseUnit() -> Self { baseOfOwnClass() }
    internal override class var baseDimension: Dimension { liters }
}
