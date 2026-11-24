// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distance_distant(_ r: Recorder) {
    r.record("pastToFuture", Date.distantPast.distance(to: Date.distantFuture))
    r.record("futureToPast", Date.distantFuture.distance(to: Date.distantPast))
}
