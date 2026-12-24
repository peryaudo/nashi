// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func requireAll<T: BitwiseCopyable & CaseIterable & CustomStringConvertible & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
private func requireSet<T: BitwiseCopyable & Equatable & OptionSet & Sendable>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ScrollContainers_compile_axis_and_option_sets(_ r: Recorder) {
    requireAll(Axis.self)
    requireSet(Axis.Set.self)
    let _: Axis.AllCases = Axis.allCases
    let _: Axis.RawValue = Int8(0)
    r.record("raw", [Int(Axis.horizontal.rawValue), Int(Axis.vertical.rawValue)])
    r.record("order", Axis.allCases.map { Int($0.rawValue) })
    r.record("descriptions", [Axis.horizontal.description, Axis.vertical.description])
    r.record("described", [String(describing: Axis.horizontal), String(describing: Axis.vertical)])
    r.record("fromRaw", (-1...2).map { Axis(rawValue: Int8($0)) != nil })
    let axisRaw: Int8 = Axis.Set.horizontal.rawValue
    r.record("axisSet", [Int(axisRaw), Int(Axis.Set.vertical.rawValue)])
    r.record("axisBoth", Int(Axis.Set([Axis.Set.horizontal, Axis.Set.vertical]).rawValue))
    r.record("axisSetRebuilt", Axis.Set(rawValue: Axis.Set.vertical.rawValue) == Axis.Set.vertical)
    r.record("axisSetContains", [Axis.Set.vertical.contains(.horizontal), Axis.Set([Axis.Set.horizontal, Axis.Set.vertical]).contains(.vertical)])
    r.record("axisSetEmpty", Axis.Set().isEmpty)
    let pinnedRaw: UInt32 = PinnedScrollableViews.sectionHeaders.rawValue
    r.record("pinned", [Int(pinnedRaw), Int(PinnedScrollableViews.sectionFooters.rawValue)])
    r.record("pinnedBoth", Int(PinnedScrollableViews([.sectionHeaders, .sectionFooters]).rawValue))
    r.record("pinnedContains", [PinnedScrollableViews.sectionHeaders.contains(.sectionFooters),
                                PinnedScrollableViews().contains(.sectionHeaders)])
}
