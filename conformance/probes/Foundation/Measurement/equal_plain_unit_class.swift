// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PlainA: Unit, @unchecked Sendable {}
final class PlainB: Unit, @unchecked Sendable {}

func probe_Foundation_Measurement_equal_plain_unit_class(_ r: Recorder) {
    let plain = Unit(symbol: "m")
    r.record("plainPlain", plain.isEqual(Unit(symbol: "m")))
    r.record("plainOtherSymbol", plain.isEqual(Unit(symbol: "n")))
    r.record("plainVsLength", plain.isEqual(UnitLength.meters))
    r.record("lengthVsPlain", UnitLength.meters.isEqual(plain))
    r.record("plainVsDimension", Unit(symbol: "zz").isEqual(Dimension(symbol: "zz", converter: UnitConverterLinear(coefficient: 1))))
    r.record("subclassAB", PlainA(symbol: "s").isEqual(PlainB(symbol: "s")))
    r.record("subclassAA", PlainA(symbol: "s").isEqual(PlainA(symbol: "s")))
    r.record("subclassVsPlain", PlainA(symbol: "s").isEqual(Unit(symbol: "s")))
    r.record("plainVsSubclass", Unit(symbol: "s").isEqual(PlainA(symbol: "s")))
}
