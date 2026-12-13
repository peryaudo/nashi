// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_units_length(_ r: Recorder) {
    let units: [UnitLength] = [
        UnitLength.megameters,
        UnitLength.kilometers,
        UnitLength.hectometers,
        UnitLength.decameters,
        UnitLength.meters,
        UnitLength.decimeters,
        UnitLength.centimeters,
        UnitLength.millimeters,
        UnitLength.micrometers,
        UnitLength.nanometers,
        UnitLength.picometers,
        UnitLength.inches,
        UnitLength.feet,
        UnitLength.yards,
        UnitLength.miles,
        UnitLength.scandinavianMiles,
        UnitLength.lightyears,
        UnitLength.nauticalMiles,
        UnitLength.fathoms,
        UnitLength.furlongs,
        UnitLength.astronomicalUnits,
        UnitLength.parsecs,
    ]
    r.record("count", units.count)
}
