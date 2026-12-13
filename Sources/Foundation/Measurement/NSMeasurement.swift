// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsmeasurement: the class Measurement
// bridges to (docs/spec/Foundation/Measurement.md, "Bridging"). Only the members the bridge
// needs are declared; the conversion and arithmetic methods of the page are not yet. The object
// is immutable, so it is its own copy, as swift-corelibs-foundation has it
// (Sources/Foundation/NSMeasurement.swift).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSMeasurement)
open class NSMeasurement: NSObject, NSCopying, NSSecureCoding {
    private let storedUnit: Unit
    private let storedValue: Double

    @objc
    open var unit: Unit {
        storedUnit
    }

    @objc
    open var doubleValue: Double {
        storedValue
    }

    @objc
    public init(doubleValue: Double, unit: Unit) {
        storedValue = doubleValue
        storedUnit = unit.copy(with: nil) as! Unit
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let unit = coder.decodeObject(of: Unit.self, forKey: "NS.unit") else { return nil }
        storedUnit = unit
        storedValue = coder.decodeDouble(forKey: "NS.value")
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md K5.
    @objc open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        coder.encode(doubleValue, forKey: "NS.value")
        coder.encode(unit, forKey: "NS.unit")
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSMeasurement else { return false }
        return self === other || (doubleValue == other.doubleValue && unit.isEqual(other.unit))
    }

    open override var hash: Int {
        // Measurement.md N5–N9.
        let magnitude = doubleValue.magnitude
        guard magnitude.isFinite else { return 0 }
        let scale = 0x1p64
        let whole = magnitude.rounded(.down)
        let remainder = magnitude - whole
        let rounded = whole + (remainder + 0.5).rounded(.down)
        let integer = UInt64(rounded.truncatingRemainder(dividingBy: scale))
        let fraction = Int64(max(magnitude - rounded, -0.5) * scale)
        let mixed = (integer &* 2_654_435_761) &+ UInt64(bitPattern: fraction)
        return Int(truncatingIfNeeded: mixed)
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}
