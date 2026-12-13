// SPDX-License-Identifier: Apache-2.0
// C1: the raw value of each of the eleven operators.
import Foundation
import ProbeKit

func probe_Foundation_KVC_c1_operator_raw_values(_ r: Recorder) {
    r.record("average", NSKeyValueOperator.averageKeyValueOperator.rawValue)
    r.record("count", NSKeyValueOperator.countKeyValueOperator.rawValue)
    r.record("distinctUnionOfArrays", NSKeyValueOperator.distinctUnionOfArraysKeyValueOperator.rawValue)
    r.record("distinctUnionOfObjects", NSKeyValueOperator.distinctUnionOfObjectsKeyValueOperator.rawValue)
    r.record("distinctUnionOfSets", NSKeyValueOperator.distinctUnionOfSetsKeyValueOperator.rawValue)
    r.record("maximum", NSKeyValueOperator.maximumKeyValueOperator.rawValue)
    r.record("minimum", NSKeyValueOperator.minimumKeyValueOperator.rawValue)
    r.record("sum", NSKeyValueOperator.sumKeyValueOperator.rawValue)
    r.record("unionOfArrays", NSKeyValueOperator.unionOfArraysKeyValueOperator.rawValue)
    r.record("unionOfObjects", NSKeyValueOperator.unionOfObjectsKeyValueOperator.rawValue)
    r.record("unionOfSets", NSKeyValueOperator.unionOfSetsKeyValueOperator.rawValue)
}
