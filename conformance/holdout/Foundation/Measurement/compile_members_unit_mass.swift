// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_members_unit_mass(_ r: Recorder) {
    let make: (Double, UnitMass) -> Measurement<UnitMass> = Measurement<UnitMass>.init(value:unit:)
    let value: WritableKeyPath<Measurement<UnitMass>, Double> = \Measurement<UnitMass>.value
    let unit: KeyPath<Measurement<UnitMass>, UnitMass> = \Measurement<UnitMass>.unit
    let converted: (Measurement<UnitMass>) -> (UnitMass) -> Measurement<UnitMass> = Measurement<UnitMass>.converted(to:)
    let add: (Measurement<UnitMass>, Measurement<UnitMass>) -> Measurement<UnitMass> = (+)
    let subtract: (Measurement<UnitMass>, Measurement<UnitMass>) -> Measurement<UnitMass> = (-)
    let scaleLeft: (Double, Measurement<UnitMass>) -> Measurement<UnitMass> = (*)
    let scaleRight: (Measurement<UnitMass>, Double) -> Measurement<UnitMass> = (*)
    let divide: (Measurement<UnitMass>, Double) -> Measurement<UnitMass> = (/)
    let divideScalar: (Double, Measurement<UnitMass>) -> Measurement<UnitMass> = (/)
    let less: (Measurement<UnitMass>, Measurement<UnitDuration>) -> Bool = (<)
    let equal: (Measurement<UnitMass>, Measurement<UnitDuration>) -> Bool = (==)
    _ = (make, value, unit, converted, add, subtract)
    _ = (scaleLeft, scaleRight, divide, divideScalar, less, equal)
    r.record("compiled", true)
}
