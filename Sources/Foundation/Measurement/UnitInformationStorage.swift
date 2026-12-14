// SPDX-License-Identifier: Apache-2.0
// Predefined symbols, coefficients and identity follow the storage probes cited in
// docs/spec/Foundation/ByteCountFormatter.md.

import ObjectiveC

@objc(NSUnitInformationStorage)
open class UnitInformationStorage: Dimension, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. The concrete dimension opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    open override class func baseUnit() -> Self {
        baseOfOwnClass()
    }

    internal override class var baseDimension: Dimension {
        bytes
    }

    @objc open class var bits: UnitInformationStorage { Predefined.bits }
    @objc open class var nibbles: UnitInformationStorage { Predefined.nibbles }
    @objc open class var bytes: UnitInformationStorage { Predefined.bytes }
    @objc open class var kibibits: UnitInformationStorage { Predefined.kibibits }
    @objc open class var kibibytes: UnitInformationStorage { Predefined.kibibytes }
    @objc open class var mebibits: UnitInformationStorage { Predefined.mebibits }
    @objc open class var mebibytes: UnitInformationStorage { Predefined.mebibytes }
    @objc open class var gibibits: UnitInformationStorage { Predefined.gibibits }
    @objc open class var gibibytes: UnitInformationStorage { Predefined.gibibytes }
    @objc open class var tebibits: UnitInformationStorage { Predefined.tebibits }
    @objc open class var tebibytes: UnitInformationStorage { Predefined.tebibytes }
    @objc open class var pebibits: UnitInformationStorage { Predefined.pebibits }
    @objc open class var pebibytes: UnitInformationStorage { Predefined.pebibytes }
    @objc open class var exbibits: UnitInformationStorage { Predefined.exbibits }
    @objc open class var exbibytes: UnitInformationStorage { Predefined.exbibytes }
    @objc open class var zebibits: UnitInformationStorage { Predefined.zebibits }
    @objc open class var zebibytes: UnitInformationStorage { Predefined.zebibytes }
    @objc open class var yobibits: UnitInformationStorage { Predefined.yobibits }
    @objc open class var yobibytes: UnitInformationStorage { Predefined.yobibytes }
    @objc open class var kilobits: UnitInformationStorage { Predefined.kilobits }
    @objc open class var kilobytes: UnitInformationStorage { Predefined.kilobytes }
    @objc open class var megabits: UnitInformationStorage { Predefined.megabits }
    @objc open class var megabytes: UnitInformationStorage { Predefined.megabytes }
    @objc open class var gigabits: UnitInformationStorage { Predefined.gigabits }
    @objc open class var gigabytes: UnitInformationStorage { Predefined.gigabytes }
    @objc open class var terabits: UnitInformationStorage { Predefined.terabits }
    @objc open class var terabytes: UnitInformationStorage { Predefined.terabytes }
    @objc open class var petabits: UnitInformationStorage { Predefined.petabits }
    @objc open class var petabytes: UnitInformationStorage { Predefined.petabytes }
    @objc open class var exabits: UnitInformationStorage { Predefined.exabits }
    @objc open class var exabytes: UnitInformationStorage { Predefined.exabytes }
    @objc open class var zettabits: UnitInformationStorage { Predefined.zettabits }
    @objc open class var zettabytes: UnitInformationStorage { Predefined.zettabytes }
    @objc open class var yottabits: UnitInformationStorage { Predefined.yottabits }
    @objc open class var yottabytes: UnitInformationStorage { Predefined.yottabytes }

    private enum Predefined {
        private static func unit(_ symbol: String, _ coefficient: Double) -> UnitInformationStorage {
            UnitInformationStorage(symbol: symbol, converter: UnitConverterLinear(coefficient: coefficient))
        }

        static let bits = unit("bit", 0.125)
        static let nibbles = unit("nibble", 0.5)
        static let bytes = unit("B", 1.0)
        static let kibibits = unit("Kib", 128.0)
        static let kibibytes = unit("KiB", 1024.0)
        static let mebibits = unit("Mib", 131072.0)
        static let mebibytes = unit("MiB", 1048576.0)
        static let gibibits = unit("Gib", 134217728.0)
        static let gibibytes = unit("GiB", 1073741824.0)
        static let tebibits = unit("Tib", 137438953472.0)
        static let tebibytes = unit("TiB", 1099511627776.0)
        static let pebibits = unit("Pib", 140737488355328.0)
        static let pebibytes = unit("PiB", 1125899906842624.0)
        static let exbibits = unit("Eib", 1.4411518807585587e+17)
        static let exbibytes = unit("EiB", 1.152921504606847e+18)
        static let zebibits = unit("Zib", 1.4757395258967641e+20)
        static let zebibytes = unit("ZiB", 1.1805916207174113e+21)
        static let yobibits = unit("Yib", 1.5111572745182865e+23)
        static let yobibytes = unit("YiB", 1.2089258196146292e+24)
        static let kilobits = unit("kb", 125.0)
        static let kilobytes = unit("kB", 1000.0)
        static let megabits = unit("Mb", 125000.0)
        static let megabytes = unit("MB", 1000000.0)
        static let gigabits = unit("Gb", 125000000.0)
        static let gigabytes = unit("GB", 1000000000.0)
        static let terabits = unit("Tb", 125000000000.0)
        static let terabytes = unit("TB", 1000000000000.0)
        static let petabits = unit("Pb", 125000000000000.0)
        static let petabytes = unit("PB", 1000000000000000.0)
        static let exabits = unit("Eb", 1.25e+17)
        static let exabytes = unit("EB", 1e+18)
        static let zettabits = unit("Zb", 1.25e+20)
        static let zettabytes = unit("ZB", 1e+21)
        static let yottabits = unit("Yb", 1.25e+23)
        static let yottabytes = unit("YB", 1e+24)
    }
}
